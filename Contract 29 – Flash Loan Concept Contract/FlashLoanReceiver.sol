// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from
    "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {SafeERC20} from
    "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract FlashLoanReceiver {
    using SafeERC20 for IERC20;

    address public immutable lender;

    bytes32 public constant CALLBACK_SUCCESS =
        keccak256("ERC3156FlashBorrower.onFlashLoan");

    error UnauthorizedLender();

    constructor(address _lender) {
        lender = _lender;
    }

    function onFlashLoan(
        address,
        address token,
        uint256 amount,
        uint256 fee,
        bytes calldata
    ) external returns (bytes32) {
        if (msg.sender != lender) {
            revert UnauthorizedLender();
        }

        IERC20 asset = IERC20(token);

        // Execute your strategy here.
        // Example: arbitrage, liquidation, refinancing.

        // Approve lender to collect principal + fee.
        asset.forceApprove(lender, amount + fee);

        return CALLBACK_SUCCESS;
    }
}
