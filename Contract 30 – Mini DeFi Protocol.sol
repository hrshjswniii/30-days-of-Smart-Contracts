// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";

interface IPriceFeed {
    function decimals() external view returns (uint8);
    function latestRoundData()
        external
        view
        returns (
            uint80,
            int256,
            uint256,
            uint256,
            uint80
        );
}

/**
 * @title MiniDeFiProtocol
 * @notice Lending, borrowing, yield generation and liquidation.
 *
 * Lenders supply an ERC20 asset and receive pool shares.
 * Borrowers deposit collateral and borrow the lending asset.
 * Borrow interest increases the value of lender shares.
 */
contract MiniDeFiProtocol is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant BPS = 10_000;
    uint256 public constant RAY = 1e27;
    uint256 public constant YEAR = 365 days;

    IERC20 public immutable lendingToken;
    IERC20 public immutable collateralToken;

    IPriceFeed public immutable lendingFeed;
    IPriceFeed public immutable collateralFeed;

    uint8 public immutable lendingDecimals;
    uint8 public immutable collateralDecimals;

    uint256 public immutable maxPriceAge;

    uint256 public immutable borrowRateBps;
    uint256 public immutable ltvBps;
    uint256 public immutable liquidationThresholdBps;
    uint256 public immutable liquidationBonusBps;

    // Lender accounting
    mapping(address => uint256) public shares;
    uint256 public totalShares;

    // Borrower accounting
    mapping(address => uint256) public debtShares;
    uint256 public totalDebtShares;

    mapping(address => uint256) public collateralDeposited;

    // Global interest index
    uint256 public borrowIndex = RAY;
    uint256 public lastAccrualTime;

    error InvalidAddress();
    error InvalidConfiguration();
    error InvalidAmount();
    error InsufficientLiquidity();
    error InsufficientShares();
    error InsufficientCollateral();
    error BorrowLimitExceeded();
    error UnhealthyPosition();
    error HealthyPosition();
    error InvalidPrice();
    error StalePrice();

    event Supplied(address indexed user, uint256 amount, uint256 shares);
    event Withdrawn(address indexed user, uint256 amount);
    event CollateralDeposited(address indexed user, uint256 amount);
    event Borrowed(address indexed user, uint256 amount);
    event Repaid(address indexed user, uint256 amount);
    event Liquidated(
        address indexed liquidator,
        address indexed borrower,
        uint256 repaid,
        uint256 collateralSeized
    );

    constructor(
        address _lendingToken,
        address _collateralToken,
        address _lendingFeed,
        address _collateralFeed,
        uint256 _maxPriceAge,
        uint256 _borrowRateBps,
        uint256 _ltvBps,
        uint256 _liquidationThresholdBps,
        uint256 _liquidationBonusBps
    ) {
        if (
            _lendingToken == address(0) ||
            _collateralToken == address(0) ||
            _lendingFeed == address(0) ||
            _collateralFeed == address(0)
        ) revert InvalidAddress();

        if (
            _lendingToken == _collateralToken ||
            _maxPriceAge == 0 ||
            _borrowRateBps > BPS ||
            _ltvBps == 0 ||
            _ltvBps >= _liquidationThresholdBps ||
            _liquidationThresholdBps > BPS ||
            _liquidationBonusBps > 2_000
        ) revert InvalidConfiguration();

        lendingToken = IERC20(_lendingToken);
        collateralToken = IERC20(_collateralToken);

        lendingFeed = IPriceFeed(_lendingFeed);
        collateralFeed = IPriceFeed(_collateralFeed);

        uint8 ld = IERC20(_lendingToken).decimals();
        uint8 cd = IERC20(_collateralToken).decimals();

        if (ld > 18 || cd > 18) revert InvalidConfiguration();

        lendingDecimals = ld;
        collateralDecimals = cd;

        maxPriceAge = _maxPriceAge;
        borrowRateBps = _borrowRateBps;
        ltvBps = _ltvBps;
        liquidationThresholdBps = _liquidationThresholdBps;
        liquidationBonusBps = _liquidationBonusBps;

        lastAccrualTime = block.timestamp;
    }

    // ---------------------------------------
    // INTEREST & POOL ACCOUNTING
    // ---------------------------------------

    function accrueInterest() public {
        uint256 elapsed = block.timestamp - lastAccrualTime;

        if (elapsed == 0) return;

        if (totalDebtShares != 0) {
            uint256 rate = Math.mulDiv(
                borrowRateBps,
                elapsed,
                BPS * YEAR
            );

            borrowIndex += Math.mulDiv(borrowIndex, rate, 1);
        }

        lastAccrualTime = block.timestamp;
    }

    function debtOf(address user) public view returns (uint256) {
        return Math.mulDiv(
            debtShares[user],
            borrowIndex,
            RAY
        );
    }

    function totalDebt() public view returns (uint256) {
        return Math.mulDiv(
            totalDebtShares,
            borrowIndex,
            RAY
        );
    }

    // Lender shares appreciate as borrower interest accrues.
    function totalAssets() public view returns (uint256) {
        return lendingToken.balanceOf(address(this)) + totalDebt();
    }

    // ---------------------------------------
    // LENDING / YIELD GENERATION
    // ---------------------------------------

    function supply(uint256 amount) external nonReentrant {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        uint256 assetsBefore = totalAssets();

        uint256 mintedShares = totalShares == 0
            ? amount
            : Math.mulDiv(amount, totalShares, assetsBefore);

        if (mintedShares == 0) revert InvalidAmount();

        lendingToken.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        shares[msg.sender] += mintedShares;
        totalShares += mintedShares;

        emit Supplied(msg.sender, amount, mintedShares);
    }

    function withdraw(uint256 shareAmount) external nonReentrant {
        if (shareAmount == 0) revert InvalidAmount();

        accrueInterest();

        if (shares[msg.sender] < shareAmount) {
            revert InsufficientShares();
        }

        uint256 assets = Math.mulDiv(
            shareAmount,
            totalAssets(),
            totalShares
        );

        if (lendingToken.balanceOf(address(this)) < assets) {
            revert InsufficientLiquidity();
        }

        shares[msg.sender] -= shareAmount;
        totalShares -= shareAmount;

        lendingToken.safeTransfer(msg.sender, assets);

        emit Withdrawn(msg.sender, assets);
    }

    // ---------------------------------------
    // COLLATERAL & BORROWING
    // ---------------------------------------

    function depositCollateral(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        collateralToken.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        collateralDeposited[msg.sender] += amount;

        emit CollateralDeposited(msg.sender, amount);
    }

    function borrow(uint256 amount) external nonReentrant {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        if (lendingToken.balanceOf(address(this)) < amount) {
            revert InsufficientLiquidity();
        }

        uint256 newDebtShares = Math.mulDiv(
            amount,
            RAY,
            borrowIndex,
            Math.Rounding.Ceil
        );

        debtShares[msg.sender] += newDebtShares;
        totalDebtShares += newDebtShares;

        if (!_withinBorrowLimit(msg.sender)) {
            revert BorrowLimitExceeded();
        }

        lendingToken.safeTransfer(msg.sender, amount);

        emit Borrowed(msg.sender, amount);
    }

    function repay(uint256 amount) external nonReentrant {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        uint256 userShares = debtShares[msg.sender];
        uint256 userDebt = debtOf(msg.sender);

        if (userShares == 0) revert InvalidAmount();

        uint256 sharesToBurn;
        uint256 actualRepayment;

        if (amount >= userDebt) {
            sharesToBurn = userShares;
            actualRepayment = userDebt;
        } else {
            sharesToBurn = Math.mulDiv(
                amount,
                RAY,
                borrowIndex
            );

            if (sharesToBurn == 0) revert InvalidAmount();

            actualRepayment = Math.mulDiv(
                sharesToBurn,
                borrowIndex,
                RAY
            );
        }

        debtShares[msg.sender] -= sharesToBurn;
        totalDebtShares -= sharesToBurn;

        lendingToken.safeTransferFrom(
            msg.sender,
            address(this),
            actualRepayment
        );

        emit Repaid(msg.sender, actualRepayment);
    }

    function withdrawCollateral(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        if (collateralDeposited[msg.sender] < amount) {
            revert InsufficientCollateral();
        }

        collateralDeposited[msg.sender] -= amount;

        if (!_isHealthy(msg.sender)) {
            revert UnhealthyPosition();
        }

        collateralToken.safeTransfer(msg.sender, amount);
    }

    // ---------------------------------------
    // LIQUIDATION
    // ---------------------------------------

    function liquidate(
        address borrower,
        uint256 repayAmount
    ) external nonReentrant {
        if (borrower == address(0) || repayAmount == 0) {
            revert InvalidAmount();
        }

        accrueInterest();

        if (_isHealthy(borrower)) revert HealthyPosition();

        uint256 userShares = debtShares[borrower];
        uint256 userDebt = debtOf(borrower);

        uint256 sharesToBurn;
        uint256 actualRepayment;

        if (repayAmount >= userDebt) {
            sharesToBurn = userShares;
            actualRepayment = userDebt;
        } else {
            sharesToBurn = Math.mulDiv(
                repayAmount,
                RAY,
                borrowIndex
            );

            if (sharesToBurn == 0) revert InvalidAmount();

            actualRepayment = Math.mulDiv(
                sharesToBurn,
                borrowIndex,
                RAY
            );
        }

        uint256 debtValue = _valueInUsd(
            actualRepayment,
            _price(lendingFeed),
            lendingDecimals
        );

        uint256 collateralValue = Math.mulDiv(
            debtValue,
            BPS + liquidationBonusBps,
            BPS
        );

        uint256 seized = Math.mulDiv(
            collateralValue,
            10 ** collateralDecimals,
            _price(collateralFeed)
        );

        if (
            seized == 0 ||
            seized > collateralDeposited[borrower]
        ) revert InsufficientCollateral();

        // Update accounting before external token transfers.
        debtShares[borrower] -= sharesToBurn;
        totalDebtShares -= sharesToBurn;
        collateralDeposited[borrower] -= seized;

        lendingToken.safeTransferFrom(
            msg.sender,
            address(this),
            actualRepayment
        );

        collateralToken.safeTransfer(msg.sender, seized);

        emit Liquidated(
            msg.sender,
            borrower,
            actualRepayment,
            seized
        );
    }

    // ---------------------------------------
    // ORACLE & RISK MANAGEMENT
    // ---------------------------------------

    function _price(IPriceFeed feed) internal view returns (uint256) {
        (, int256 answer,, uint256 updatedAt,) = feed.latestRoundData();

        if (answer <= 0) revert InvalidPrice();

        if (
            updatedAt == 0 ||
            updatedAt > block.timestamp ||
            block.timestamp - updatedAt > maxPriceAge
        ) revert StalePrice();

        uint8 decimals_ = feed.decimals();

        if (decimals_ > 18) {
            return uint256(answer) / (10 ** (decimals_ - 18));
        }

        return uint256(answer) * (10 ** (18 - decimals_));
    }

    function _valueInUsd(
        uint256 amount,
        uint256 price,
        uint8 decimals_
    ) internal pure returns (uint256) {
        return Math.mulDiv(amount, price, 10 ** decimals_);
    }

    function _withinBorrowLimit(address user) internal view returns (bool) {
        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _price(collateralFeed),
            collateralDecimals
        );

        uint256 debtValue = _valueInUsd(
            debtOf(user),
            _price(lendingFeed),
            lendingDecimals
        );

        return debtValue <= Math.mulDiv(collateralValue, ltvBps, BPS);
    }

    function _isHealthy(address user) internal view returns (bool) {
        uint256 debt = debtOf(user);

        if (debt == 0) return true;

        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _price(collateralFeed),
            collateralDecimals
        );

        uint256 debtValue = _valueInUsd(
            debt,
            _price(lendingFeed),
            lendingDecimals
        );

        return debtValue <= Math.mulDiv(
            collateralValue,
            liquidationThresholdBps,
            BPS
        );
    }

    function healthFactor(address user) external view returns (uint256) {
        uint256 debtValue = _valueInUsd(
            debtOf(user),
            _price(lendingFeed),
            lendingDecimals
        );

        if (debtValue == 0) return type(uint256).max;

        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _price(collateralFeed),
            collateralDecimals
        );

        return Math.mulDiv(
            collateralValue,
            liquidationThresholdBps * 1e18,
            BPS * debtValue
        );
    }
}
