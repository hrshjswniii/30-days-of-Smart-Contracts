// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from
    "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {SafeERC20} from
    "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {ReentrancyGuard} from
    "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

import {Ownable} from
    "@openzeppelin/contracts/access/Ownable.sol";

import {Math} from
    "@openzeppelin/contracts/utils/math/Math.sol";

/**
 * @title YieldFarming
 * @notice Stake ERC20 tokens and earn ERC20 rewards over time.
 *
 * Features:
 * - Time-based reward emissions
 * - Reward-per-token accounting
 * - Dynamic reward funding
 * - Partial and full withdrawals
 * - Emergency withdrawal
 * - Owner-controlled reward distribution
 */
contract YieldFarming is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant PRECISION = 1e18;

    IERC20 public immutable stakingToken;
    IERC20 public immutable rewardToken;

    uint256 public immutable rewardsDuration;

    // Total amount of tokens currently staked.
    uint256 public totalStaked;

    // Reward emission rate per second.
    uint256 public rewardRate;

    // Reward schedule timestamps.
    uint256 public lastUpdateTime;
    uint256 public periodFinish;

    // Accumulated rewards per staked token.
    uint256 public rewardPerTokenStored;

    // User accounting.
    mapping(address => uint256) public balances;
    mapping(address => uint256) public userRewardPerTokenPaid;
    mapping(address => uint256) public rewards;

    // -----------------------------------------
    // ERRORS
    // -----------------------------------------

    error ZeroAmount();
    error InvalidAddress();
    error InvalidDuration();
    error InsufficientStake();
    error RewardPeriodActive();
    error InsufficientRewardFunding();
    error UnsupportedToken();

    // -----------------------------------------
    // EVENTS
    // -----------------------------------------

    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event RewardPaid(address indexed user, uint256 reward);

    event RewardNotified(
        uint256 reward,
        uint256 rewardRate,
        uint256 periodFinish
    );

    event EmergencyWithdrawn(
        address indexed user,
        uint256 amount
    );

    // -----------------------------------------
    // CONSTRUCTOR
    // -----------------------------------------

    constructor(
        address _stakingToken,
        address _rewardToken,
        uint256 _rewardsDuration,
        address initialOwner
    ) Ownable(initialOwner) {
        if (
            _stakingToken == address(0) ||
            _rewardToken == address(0) ||
            initialOwner == address(0)
        ) revert InvalidAddress();

        if (_rewardsDuration == 0) {
            revert InvalidDuration();
        }

        stakingToken = IERC20(_stakingToken);
        rewardToken = IERC20(_rewardToken);
        rewardsDuration = _rewardsDuration;
    }

    // -----------------------------------------
    // REWARD ACCOUNTING
    // -----------------------------------------

    function lastTimeRewardApplicable()
        public
        view
        returns (uint256)
    {
        return Math.min(block.timestamp, periodFinish);
    }

    /**
     * @notice Calculates accumulated rewards per staked token.
     */
    function rewardPerToken()
        public
        view
        returns (uint256)
    {
        if (totalStaked == 0) {
            return rewardPerTokenStored;
        }

        uint256 elapsed =
            lastTimeRewardApplicable() - lastUpdateTime;

        uint256 additionalRewardPerToken = Math.mulDiv(
            elapsed * rewardRate,
            PRECISION,
            totalStaked
        );

        return rewardPerTokenStored + additionalRewardPerToken;
    }

    /**
     * @notice Calculates a user's currently earned rewards.
     */
    function earned(address account)
        public
        view
        returns (uint256)
    {
        uint256 accumulatedPerToken =
            rewardPerToken() - userRewardPerTokenPaid[account];

        uint256 newlyEarned = Math.mulDiv(
            balances[account],
            accumulatedPerToken,
            PRECISION
        );

        return rewards[account] + newlyEarned;
    }

    /**
     * @dev Updates global and individual reward accounting.
     */
    modifier updateReward(address account) {
        rewardPerTokenStored = rewardPerToken();
        lastUpdateTime = lastTimeRewardApplicable();

        if (account != address(0)) {
            rewards[account] = earned(account);

            userRewardPerTokenPaid[account] =
                rewardPerTokenStored;
        }

        _;
    }

    // -----------------------------------------
    // STAKING
    // -----------------------------------------

    /**
     * @notice Deposit staking tokens into the farm.
     */
    function stake(uint256 amount)
        external
        nonReentrant
        updateReward(msg.sender)
    {
        if (amount == 0) revert ZeroAmount();

        balances[msg.sender] += amount;
        totalStaked += amount;

        stakingToken.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );

        emit Staked(msg.sender, amount);
    }

    // -----------------------------------------
    // WITHDRAWAL
    // -----------------------------------------

    /**
     * @notice Withdraw a specified amount of staked tokens.
     */
    function withdraw(uint256 amount)
        external
        nonReentrant
        updateReward(msg.sender)
    {
        if (amount == 0) revert ZeroAmount();

        uint256 userBalance = balances[msg.sender];

        if (userBalance < amount) {
            revert InsufficientStake();
        }

        balances[msg.sender] = userBalance - amount;
        totalStaked -= amount;

        stakingToken.safeTransfer(msg.sender, amount);

        emit Withdrawn(msg.sender, amount);
    }

    // -----------------------------------------
    // CLAIM REWARDS
    // -----------------------------------------

    /**
     * @notice Claim accumulated farming rewards.
     */
    function getReward()
        external
        nonReentrant
        updateReward(msg.sender)
    {
        uint256 reward = rewards[msg.sender];

        if (reward == 0) revert ZeroAmount();

        rewards[msg.sender] = 0;

        rewardToken.safeTransfer(msg.sender, reward);

        emit RewardPaid(msg.sender, reward);
    }

    /**
     * @notice Withdraw all stake and claim outstanding rewards.
     */
    function exit()
        external
        nonReentrant
        updateReward(msg.sender)
    {
        uint256 stakedAmount = balances[msg.sender];
        uint256 reward = rewards[msg.sender];

        if (stakedAmount == 0 && reward == 0) {
            revert ZeroAmount();
        }

        if (stakedAmount != 0) {
            balances[msg.sender] = 0;
            totalStaked -= stakedAmount;

            stakingToken.safeTransfer(
                msg.sender,
                stakedAmount
            );

            emit Withdrawn(msg.sender, stakedAmount);
        }

        if (reward != 0) {
            rewards[msg.sender] = 0;

            rewardToken.safeTransfer(
                msg.sender,
                reward
            );

            emit RewardPaid(msg.sender, reward);
        }
    }

    // -----------------------------------------
    // REWARD FUNDING
    // -----------------------------------------

    /**
     * @notice Fund and start a new reward distribution period.
     * @dev Any remaining rewards from the previous period
     *      are rolled into the new schedule.
     */
    function notifyRewardAmount(uint256 reward)
        external
        onlyOwner
        nonReentrant
        updateReward(address(0))
    {
        if (reward == 0) revert ZeroAmount();

        rewardToken.safeTransferFrom(
            msg.sender,
            address(this),
            reward
        );

        uint256 newReward;

        if (block.timestamp >= periodFinish) {
            newReward = reward;
        } else {
            uint256 remaining =
                periodFinish - block.timestamp;

            uint256 leftover = remaining * rewardRate;

            newReward = reward + leftover;
        }

        uint256 newRate = newReward / rewardsDuration;

        // Rewards must be backed by actual available tokens.
        uint256 rewardBalance =
            rewardToken.balanceOf(address(this));

        uint256 availableRewards;

        if (address(rewardToken) == address(stakingToken)) {
            availableRewards = rewardBalance - totalStaked;
        } else {
            availableRewards = rewardBalance;
        }

        if (newRate > availableRewards / rewardsDuration) {
            revert InsufficientRewardFunding();
        }

        rewardRate = newRate;
        lastUpdateTime = block.timestamp;
        periodFinish = block.timestamp + rewardsDuration;

        emit RewardNotified(
            reward,
            newRate,
            periodFinish
        );
    }

    // -----------------------------------------
    // EMERGENCY WITHDRAWAL
    // -----------------------------------------

    /**
     * @notice Withdraw stake without claiming pending rewards.
     * @dev Pending rewards are forfeited.
     */
    function emergencyWithdraw()
        external
        nonReentrant
        updateReward(msg.sender)
    {
        uint256 amount = balances[msg.sender];

        if (amount == 0) revert ZeroAmount();

        balances[msg.sender] = 0;
        totalStaked -= amount;

        // Discard the user's pending rewards.
        rewards[msg.sender] = 0;

        stakingToken.safeTransfer(msg.sender, amount);

        emit EmergencyWithdrawn(msg.sender, amount);
    }

    // -----------------------------------------
    // VIEW FUNCTIONS
    // -----------------------------------------

    function getUserInfo(address account)
        external
        view
        returns (
            uint256 stakedAmount,
            uint256 pendingRewards,
            uint256 currentRewardPerToken
        )
    {
        return (
            balances[account],
            earned(account),
            rewardPerToken()
        );
    }

    function getRemainingRewardTime()
        external
        view
        returns (uint256)
    {
        if (block.timestamp >= periodFinish) {
            return 0;
        }

        return periodFinish - block.timestamp;
    }

    function getRewardRate()
        external
        view
        returns (uint256)
    {
        return rewardRate;
    }

    // -----------------------------------------
    // TOKEN RECOVERY
    // -----------------------------------------

    /**
     * @notice Recover unrelated tokens accidentally sent here.
     * @dev Staking and reward tokens cannot be recovered.
     */
    function recoverToken(
        address token,
        address recipient,
        uint256 amount
    )
        external
        onlyOwner
        nonReentrant
    {
        if (recipient == address(0)) revert InvalidAddress();

        if (
            token == address(stakingToken) ||
            token == address(rewardToken)
        ) revert UnsupportedToken();

        IERC20(token).safeTransfer(recipient, amount);
    }
}
