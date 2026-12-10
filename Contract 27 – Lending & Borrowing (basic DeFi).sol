// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from
    "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {SafeERC20} from
    "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {ReentrancyGuard} from
    "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

import {Math} from
    "@openzeppelin/contracts/utils/math/Math.sol";

interface AggregatorV3Interface {
    function decimals() external view returns (uint8);

    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
}

/**
 * @title BasicLendingMarket
 * @notice Single-market collateralized lending protocol.
 *
 * Users:
 * 1. Supply the lending asset and receive supply shares.
 * 2. Deposit collateral.
 * 3. Borrow against their collateral.
 * 4. Repay debt and withdraw collateral.
 *
 * Liquidators can repay unhealthy positions and receive
 * collateral with a liquidation bonus.
 */
contract BasicLendingMarket is ReentrancyGuard {
    using SafeERC20 for IERC20;

    // -----------------------------------------
    // CONSTANTS
    // -----------------------------------------

    uint256 public constant WAD = 1e18;
    uint256 public constant RAY = 1e27;
    uint256 public constant BPS = 10_000;
    uint256 public constant YEAR = 365 days;

    // -----------------------------------------
    // IMMUTABLE CONFIGURATION
    // -----------------------------------------

    IERC20 public immutable lendingAsset;
    IERC20 public immutable collateralAsset;

    AggregatorV3Interface public immutable lendingPriceFeed;
    AggregatorV3Interface public immutable collateralPriceFeed;

    uint8 public immutable lendingDecimals;
    uint8 public immutable collateralDecimals;

    uint256 public immutable maxPriceAge;

    // Annual interest rate, e.g. 500 = 5%.
    uint256 public immutable annualRateBps;

    // Borrow limit relative to collateral value.
    uint256 public immutable ltvBps;

    // Liquidation threshold must be greater than LTV.
    uint256 public immutable liquidationThresholdBps;

    // Liquidator receives extra collateral.
    uint256 public immutable liquidationBonusBps;

    // -----------------------------------------
    // LENDING ACCOUNTING
    // -----------------------------------------

    mapping(address => uint256) public supplyShares;
    uint256 public totalSupplyShares;

    // -----------------------------------------
    // BORROWING ACCOUNTING
    // -----------------------------------------

    mapping(address => uint256) public borrowShares;
    uint256 public totalBorrowShares;

    // Global debt index. Starts at 1.0 RAY.
    uint256 public borrowIndex = RAY;

    uint256 public lastAccrualTime;

    // -----------------------------------------
    // COLLATERAL ACCOUNTING
    // -----------------------------------------

    mapping(address => uint256) public collateralDeposited;

    // -----------------------------------------
    // ERRORS
    // -----------------------------------------

    error InvalidConfiguration();
    error InvalidAmount();
    error InvalidAddress();
    error InsufficientLiquidity();
    error InsufficientShares();
    error InsufficientCollateral();
    error BorrowLimitExceeded();
    error PositionHealthy();
    error PositionUnhealthy();
    error StalePrice();
    error InvalidPrice();
    error InvalidRepayment();
    error ZeroShares();

    // -----------------------------------------
    // EVENTS
    // -----------------------------------------

    event Supplied(address indexed user, uint256 amount, uint256 shares);
    event Withdrawn(address indexed user, uint256 amount, uint256 shares);

    event CollateralDeposited(address indexed user, uint256 amount);
    event CollateralWithdrawn(address indexed user, uint256 amount);

    event Borrowed(address indexed user, uint256 amount, uint256 debtShares);
    event Repaid(address indexed user, uint256 amount, uint256 debtShares);

    event Liquidated(
        address indexed liquidator,
        address indexed borrower,
        uint256 repaidAmount,
        uint256 collateralSeized
    );

    event InterestAccrued(uint256 newBorrowIndex, uint256 totalDebt);

    // -----------------------------------------
    // CONSTRUCTOR
    // -----------------------------------------

    constructor(
        address _lendingAsset,
        address _collateralAsset,
        address _lendingFeed,
        address _collateralFeed,
        uint256 _maxPriceAge,
        uint256 _annualRateBps,
        uint256 _ltvBps,
        uint256 _liquidationThresholdBps,
        uint256 _liquidationBonusBps
    ) {
        if (
            _lendingAsset == address(0) ||
            _collateralAsset == address(0) ||
            _lendingFeed == address(0) ||
            _collateralFeed == address(0)
        ) revert InvalidAddress();

        if (
            _lendingAsset == _collateralAsset ||
            _maxPriceAge == 0 ||
            _annualRateBps > BPS ||
            _ltvBps == 0 ||
            _ltvBps >= _liquidationThresholdBps ||
            _liquidationThresholdBps > BPS ||
            _liquidationBonusBps > 2_000
        ) revert InvalidConfiguration();

        lendingAsset = IERC20(_lendingAsset);
        collateralAsset = IERC20(_collateralAsset);

        lendingPriceFeed = AggregatorV3Interface(_lendingFeed);
        collateralPriceFeed = AggregatorV3Interface(_collateralFeed);

        uint8 assetDecimals = IERC20(_lendingAsset).decimals();
        uint8 collDecimals = IERC20(_collateralAsset).decimals();

        // Limit decimal exponents to simplify safe normalization.
        if (assetDecimals > 18 || collDecimals > 18) {
            revert InvalidConfiguration();
        }

        lendingDecimals = assetDecimals;
        collateralDecimals = collDecimals;

        maxPriceAge = _maxPriceAge;
        annualRateBps = _annualRateBps;
        ltvBps = _ltvBps;
        liquidationThresholdBps = _liquidationThresholdBps;
        liquidationBonusBps = _liquidationBonusBps;

        lastAccrualTime = block.timestamp;
    }

    // -----------------------------------------
    // INTEREST ACCRUAL
    // -----------------------------------------

    /**
     * @dev Updates the global borrow index.
     * Interest compounds whenever accrual is triggered.
     */
    function accrueInterest() public {
        uint256 elapsed = block.timestamp - lastAccrualTime;

        if (elapsed == 0) return;

        if (totalBorrowShares != 0) {
            uint256 interestFactor = Math.mulDiv(
                annualRateBps,
                elapsed,
                BPS * YEAR
            );

            borrowIndex += Math.mulDiv(
                borrowIndex,
                interestFactor,
                WAD
            );
        }

        lastAccrualTime = block.timestamp;

        emit InterestAccrued(borrowIndex, totalDebt());
    }

    function totalDebt() public view returns (uint256) {
        return Math.mulDiv(
            totalBorrowShares,
            borrowIndex,
            RAY
        );
    }

    function debtOf(address user) public view returns (uint256) {
        return Math.mulDiv(
            borrowShares[user],
            borrowIndex,
            RAY
        );
    }

    // -----------------------------------------
    // SUPPLY / LEND
    // -----------------------------------------

    /**
     * @notice Supply lending assets and receive pool shares.
     */
    function supply(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        uint256 assetsBefore = totalAssets();

        uint256 shares;

        if (totalSupplyShares == 0) {
            shares = amount;
        } else {
            if (assetsBefore == 0) revert InvalidConfiguration();

            shares = Math.mulDiv(
                amount,
                totalSupplyShares,
                assetsBefore
            );
        }

        if (shares == 0) revert ZeroShares();

        lendingAsset.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        supplyShares[msg.sender] += shares;
        totalSupplyShares += shares;

        emit Supplied(msg.sender, amount, shares);
    }

    /**
     * @notice Withdraw supplied assets plus accrued interest.
     */
    function withdrawSupply(uint256 shares)
        external
        nonReentrant
    {
        if (shares == 0) revert InvalidAmount();

        accrueInterest();

        uint256 userShares = supplyShares[msg.sender];

        if (userShares < shares) revert InsufficientShares();

        uint256 assets = Math.mulDiv(
            shares,
            totalAssets(),
            totalSupplyShares
        );

        if (assets == 0) revert InvalidAmount();

        // The pool cannot withdraw assets currently borrowed.
        if (lendingAsset.balanceOf(address(this)) < assets) {
            revert InsufficientLiquidity();
        }

        supplyShares[msg.sender] = userShares - shares;
        totalSupplyShares -= shares;

        lendingAsset.safeTransfer(msg.sender, assets);

        emit Withdrawn(msg.sender, assets, shares);
    }

    /**
     * @notice Total assets controlled by the lending pool.
     */
    function totalAssets() public view returns (uint256) {
        return lendingAsset.balanceOf(address(this)) + totalDebt();
    }

    // -----------------------------------------
    // COLLATERAL
    // -----------------------------------------

    function depositCollateral(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        collateralAsset.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        collateralDeposited[msg.sender] += amount;

        emit CollateralDeposited(msg.sender, amount);
    }

    function withdrawCollateral(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        uint256 userCollateral = collateralDeposited[msg.sender];

        if (userCollateral < amount) {
            revert InsufficientCollateral();
        }

        collateralDeposited[msg.sender] = userCollateral - amount;

        // Existing debt must remain within the liquidation threshold.
        if (!_isHealthy(msg.sender)) {
            revert PositionUnhealthy();
        }

        collateralAsset.safeTransfer(msg.sender, amount);

        emit CollateralWithdrawn(msg.sender, amount);
    }

    // -----------------------------------------
    // BORROW
    // -----------------------------------------

    function borrow(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        if (lendingAsset.balanceOf(address(this)) < amount) {
            revert InsufficientLiquidity();
        }

        uint256 shares = Math.mulDiv(
            amount,
            RAY,
            borrowIndex,
            Math.Rounding.Ceil
        );

        if (shares == 0) revert ZeroShares();

        borrowShares[msg.sender] += shares;
        totalBorrowShares += shares;

        // Verify the new debt against the borrow LTV.
        if (!_withinBorrowLimit(msg.sender)) {
            revert BorrowLimitExceeded();
        }

        lendingAsset.safeTransfer(msg.sender, amount);

        emit Borrowed(msg.sender, amount, shares);
    }

    // -----------------------------------------
    // REPAY
    // -----------------------------------------

    /**
     * @notice Repay all or part of the caller's debt.
     * @param amount Maximum amount of lending tokens to repay.
     */
    function repay(uint256 amount)
        external
        nonReentrant
    {
        if (amount == 0) revert InvalidAmount();

        accrueInterest();

        uint256 userShares = borrowShares[msg.sender];

        if (userShares == 0) revert InvalidRepayment();

        uint256 userDebt = debtOf(msg.sender);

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

            if (sharesToBurn == 0) revert ZeroShares();

            actualRepayment = Math.mulDiv(
                sharesToBurn,
                borrowIndex,
                RAY
            );
        }

        borrowShares[msg.sender] = userShares - sharesToBurn;
        totalBorrowShares -= sharesToBurn;

        lendingAsset.safeTransferFrom(
            msg.sender,
            address(this),
            actualRepayment
        );

        emit Repaid(msg.sender, actualRepayment, sharesToBurn);
    }

    // -----------------------------------------
    // LIQUIDATION
    // -----------------------------------------

    /**
     * @notice Liquidate an unhealthy borrowing position.
     * @dev Liquidator repays debt and receives collateral plus bonus.
     */
    function liquidate(
        address borrower,
        uint256 repayAmount
    )
        external
        nonReentrant
    {
        if (borrower == address(0)) revert InvalidAddress();
        if (repayAmount == 0) revert InvalidAmount();

        accrueInterest();

        if (_isHealthy(borrower)) revert PositionHealthy();

        uint256 userShares = borrowShares[borrower];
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

            if (sharesToBurn == 0) revert ZeroShares();

            actualRepayment = Math.mulDiv(
                sharesToBurn,
                borrowIndex,
                RAY
            );
        }

        uint256 debtValueUsd = _valueInUsd(
            actualRepayment,
            _getPrice(lendingPriceFeed),
            lendingDecimals
        );

        uint256 collateralValueToSeize = Math.mulDiv(
            debtValueUsd,
            BPS + liquidationBonusBps,
            BPS
        );

        uint256 collateralToSeize = Math.mulDiv(
            collateralValueToSeize,
            10 ** collateralDecimals,
            _getPrice(collateralPriceFeed)
        );

        if (
            collateralToSeize == 0 ||
            collateralToSeize > collateralDeposited[borrower]
        ) {
            revert InsufficientCollateral();
        }

        // Update debt and collateral before external transfers.
        borrowShares[borrower] = userShares - sharesToBurn;
        totalBorrowShares -= sharesToBurn;

        collateralDeposited[borrower] -= collateralToSeize;

        lendingAsset.safeTransferFrom(
            msg.sender,
            address(this),
            actualRepayment
        );

        collateralAsset.safeTransfer(
            msg.sender,
            collateralToSeize
        );

        emit Liquidated(
            msg.sender,
            borrower,
            actualRepayment,
            collateralToSeize
        );
    }

    // -----------------------------------------
    // PRICE ORACLE
    // -----------------------------------------

    /**
     * @dev Returns the latest feed price normalized to 18 decimals.
     */
    function _getPrice(
        AggregatorV3Interface feed
    ) internal view returns (uint256) {
        (
            ,
            int256 answer,
            ,
            uint256 updatedAt,

        ) = feed.latestRoundData();

        if (answer <= 0) revert InvalidPrice();

        if (
            updatedAt == 0 ||
            updatedAt > block.timestamp ||
            block.timestamp - updatedAt > maxPriceAge
        ) {
            revert StalePrice();
        }

        uint8 feedDecimals = feed.decimals();

        if (feedDecimals > 18) {
            return uint256(answer) / (10 ** (feedDecimals - 18));
        }

        return uint256(answer) * (10 ** (18 - feedDecimals));
    }

    function _valueInUsd(
        uint256 tokenAmount,
        uint256 priceWad,
        uint8 tokenDecimals
    ) internal pure returns (uint256) {
        return Math.mulDiv(
            tokenAmount,
            priceWad,
            10 ** tokenDecimals
        );
    }

    // -----------------------------------------
    // HEALTH CHECKS
    // -----------------------------------------

    function _withinBorrowLimit(
        address user
    ) internal view returns (bool) {
        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _getPrice(collateralPriceFeed),
            collateralDecimals
        );

        uint256 debtValue = _valueInUsd(
            debtOf(user),
            _getPrice(lendingPriceFeed),
            lendingDecimals
        );

        uint256 maxDebt = Math.mulDiv(
            collateralValue,
            ltvBps,
            BPS
        );

        return debtValue <= maxDebt;
    }

    function _isHealthy(
        address user
    ) internal view returns (bool) {
        uint256 debt = debtOf(user);

        if (debt == 0) return true;

        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _getPrice(collateralPriceFeed),
            collateralDecimals
        );

        uint256 debtValue = _valueInUsd(
            debt,
            _getPrice(lendingPriceFeed),
            lendingDecimals
        );

        uint256 liquidationLimit = Math.mulDiv(
            collateralValue,
            liquidationThresholdBps,
            BPS
        );

        return debtValue <= liquidationLimit;
    }

    // -----------------------------------------
    // USER-FACING VIEWS
    // -----------------------------------------

    function getHealthFactor(
        address user
    ) external view returns (uint256) {
        uint256 debt = debtOf(user);

        if (debt == 0) return type(uint256).max;

        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _getPrice(collateralPriceFeed),
            collateralDecimals
        );

        uint256 debtValue = _valueInUsd(
            debt,
            _getPrice(lendingPriceFeed),
            lendingDecimals
        );

        return Math.mulDiv(
            collateralValue,
            liquidationThresholdBps * WAD,
            BPS * debtValue
        );
    }

    function getBorrowLimit(
        address user
    ) external view returns (uint256) {
        uint256 collateralValue = _valueInUsd(
            collateralDeposited[user],
            _getPrice(collateralPriceFeed),
            collateralDecimals
        );

        uint256 maxDebtUsd = Math.mulDiv(
            collateralValue,
            ltvBps,
            BPS
        );

        return Math.mulDiv(
            maxDebtUsd,
            10 ** lendingDecimals,
            _getPrice(lendingPriceFeed)
        );
    }
}
