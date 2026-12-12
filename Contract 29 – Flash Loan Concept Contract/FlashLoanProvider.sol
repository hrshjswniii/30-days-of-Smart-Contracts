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

// ERC-3156 borrower interface
interface IFlashBorrower {
    function onFlashLoan(
        address initiator,
        address token,
        uint256 amount,
        uint256 fee,
        bytes calldata data
    ) external returns (bytes32);
}

contract FlashLoanProvider is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant BPS = 10_000;

    uint256 public immutable feeBps;

    bytes32 public constant CALLBACK_SUCCESS =
        keccak256("ERC3156FlashBorrower.onFlashLoan");

    error UnsupportedToken();
    error InsufficientLiquidity();
    error InvalidBorrower();
    error CallbackFailed();
    error RepaymentFailed();

    event FlashLoanExecuted(
        address indexed borrower,
        address indexed token,
        uint256 amount,
        uint256 fee
    );

    constructor(uint256 _feeBps) {
        require(_feeBps <= 1_000, "Fee too high");
        feeBps = _feeBps;
    }

    // Maximum tokens available for flash lending.
    function maxFlashLoan(address token)
        external
        view
        returns (uint256)
    {
        return IERC20(token).balanceOf(address(this));
    }

    // Calculate the flash loan fee.
    function flashFee(address token, uint256 amount)
        public
        view
        returns (uint256)
    {
        if (token == address(0)) revert UnsupportedToken();

        return Math.mulDiv(
            amount,
            feeBps,
            BPS,
            Math.Rounding.Ceil
        );
    }

    /**
     * @notice Execute a flash loan.
     * @dev Borrow, callback, and repayment happen atomically.
     */
    function flashLoan(
        IFlashBorrower borrower,
        address token,
        uint256 amount,
        bytes calldata data
    ) external nonReentrant returns (bool) {
        if (address(borrower) == address(0)) {
            revert InvalidBorrower();
        }

        IERC20 asset = IERC20(token);

        uint256 balanceBefore = asset.balanceOf(address(this));

        if (amount > balanceBefore) {
            revert InsufficientLiquidity();
        }

        uint256 fee = flashFee(token, amount);

        // 1. Transfer tokens to borrower.
        asset.safeTransfer(address(borrower), amount);

        // 2. Execute borrower's strategy.
        bytes32 result = borrower.onFlashLoan(
            msg.sender,
            token,
            amount,
            fee,
            data
        );

        if (result != CALLBACK_SUCCESS) {
            revert CallbackFailed();
        }

        // 3. Collect principal + fee.
        asset.safeTransferFrom(
            address(borrower),
            address(this),
            amount + fee
        );

        // 4. Verify repayment and fee receipt.
        if (asset.balanceOf(address(this)) < balanceBefore + fee) {
            revert RepaymentFailed();
        }

        emit FlashLoanExecuted(
            address(borrower),
            token,
            amount,
            fee
        );

        return true;
    }
}
