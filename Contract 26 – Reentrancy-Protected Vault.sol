// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ReentrancyGuard} from
    "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

import {Ownable} from
    "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ReentrancyProtectedVault
 * @notice ETH savings vault with individual user balances.
 * @dev Uses Checks-Effects-Interactions and ReentrancyGuard.
 */
contract ReentrancyProtectedVault is Ownable, ReentrancyGuard {

    // ---------------------------------------
    // STATE VARIABLES
    // ---------------------------------------

    mapping(address => uint256) public balances;

    // Total user liabilities held by the vault.
    uint256 public totalDeposits;

    // Emergency control: only deposits can be paused.
    bool public depositsPaused;

    // ---------------------------------------
    // CUSTOM ERRORS
    // ---------------------------------------

    error ZeroAmount();
    error ZeroAddress();
    error DepositsArePaused();
    error InsufficientBalance();
    error TransferFailed();
    error NoSurplusAvailable();

    // ---------------------------------------
    // EVENTS
    // ---------------------------------------

    event Deposited(
        address indexed user,
        uint256 amount
    );

    event Withdrawn(
        address indexed user,
        address indexed recipient,
        uint256 amount
    );

    event DepositStatusChanged(bool paused);

    event SurplusRecovered(
        address indexed recipient,
        uint256 amount
    );

    // ---------------------------------------
    // CONSTRUCTOR
    // ---------------------------------------

    constructor(address initialOwner)
        Ownable(initialOwner)
    {}

    // ---------------------------------------
    // DEPOSIT
    // ---------------------------------------

    function deposit()
        external
        payable
        nonReentrant
    {
        if (depositsPaused) revert DepositsArePaused();
        if (msg.value == 0) revert ZeroAmount();

        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    // ---------------------------------------
    // WITHDRAW
    // ---------------------------------------

    function withdraw(uint256 amount)
        external
        nonReentrant
    {
        _withdraw(msg.sender, msg.sender, amount);
    }

    // Withdraw to another wallet while spending
    // only the caller's own vault balance.
    function withdrawTo(
        address payable recipient,
        uint256 amount
    )
        external
        nonReentrant
    {
        if (recipient == address(0)) revert ZeroAddress();

        _withdraw(msg.sender, recipient, amount);
    }

    // Withdraw the caller's entire balance.
    function withdrawAll()
        external
        nonReentrant
    {
        uint256 amount = balances[msg.sender];

        _withdraw(msg.sender, msg.sender, amount);
    }

    // ---------------------------------------
    // INTERNAL WITHDRAWAL LOGIC
    // ---------------------------------------

    function _withdraw(
        address user,
        address payable recipient,
        uint256 amount
    ) private {
        if (amount == 0) revert ZeroAmount();

        uint256 userBalance = balances[user];

        if (userBalance < amount) {
            revert InsufficientBalance();
        }

        // 1. CHECKS
        // All validations have been completed.

        // 2. EFFECTS
        // Update accounting BEFORE sending ETH.
        balances[user] = userBalance - amount;
        totalDeposits -= amount;

        // 3. INTERACTIONS
        // External call happens only after state updates.
        (bool success,) = recipient.call{value: amount}("");

        if (!success) revert TransferFailed();

        emit Withdrawn(user, recipient, amount);
    }

    // ---------------------------------------
    // EMERGENCY DEPOSIT CONTROL
    // ---------------------------------------

    function setDepositsPaused(bool paused)
        external
        onlyOwner
    {
        depositsPaused = paused;

        emit DepositStatusChanged(paused);
    }

    // Withdrawals intentionally remain available
    // even when new deposits are paused.

    // ---------------------------------------
    // SURPLUS MANAGEMENT
    // ---------------------------------------

    /**
     * @notice Recover ETH that exceeds user liabilities.
     * @dev Forced ETH can create surplus without a deposit.
     */
    function recoverSurplus(
        address payable recipient
    )
        external
        onlyOwner
        nonReentrant
    {
        if (recipient == address(0)) revert ZeroAddress();

        uint256 vaultBalance = address(this).balance;

        // User deposits are liabilities and cannot be recovered.
        uint256 surplus = vaultBalance - totalDeposits;

        if (surplus == 0) revert NoSurplusAvailable();

        (bool success,) = recipient.call{value: surplus}("");

        if (!success) revert TransferFailed();

        emit SurplusRecovered(recipient, surplus);
    }

    // ---------------------------------------
    // VIEW FUNCTIONS
    // ---------------------------------------

    function getBalance(address user)
        external
        view
        returns (uint256)
    {
        return balances[user];
    }

    function getVaultBalance()
        external
        view
        returns (uint256)
    {
        return address(this).balance;
    }

    function getTotalLiabilities()
        external
        view
        returns (uint256)
    {
        return totalDeposits;
    }

    function getSurplus()
        external
        view
        returns (uint256)
    {
        uint256 vaultBalance = address(this).balance;

        return vaultBalance > totalDeposits
            ? vaultBalance - totalDeposits
            : 0;
    }
}
