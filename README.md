<div align="center">

# 💎 30 Days of Smart Contracts

### *Mastering Solidity, EVM Architecture, and Web3 Smart Contract Engineering*

![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.20%20%2F%20%5E0.8.24-363636?style=for-the-badge&logo=solidity&logoColor=white)
![EVM](https://img.shields.io/badge/EVM-Compatible-627EEA?style=for-the-badge&logo=ethereum&logoColor=white)
![OpenZeppelin](https://img.shields.io/badge/OpenZeppelin-Contracts-4E5EE4?style=for-the-badge&logo=openzeppelin&logoColor=white)
![Chainlink](https://img.shields.io/badge/Chainlink-Oracles%20%26%20VRF-375BD2?style=for-the-badge&logo=chainlink&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)
![Status](https://img.shields.io/badge/Progress-30%20%2F%2030%20Days-brightgreen?style=for-the-badge)

<p align="center">
  A hands-on, progressive challenge building production-ready smart contracts from core Solidity fundamentals to advanced DeFi mechanics, tokenomics, access control, security patterns, and state architecture.
</p>

---

</div>

## 📑 Table of Contents
- [📖 About The Challenge](#-about-the-challenge)
- [⚡ Tech Stack & Tools](#-tech-stack--tools)
- [📊 Smart Contract Index](#-smart-contract-index)
- [🧠 Core Concepts Covered](#-core-concepts-covered)
- [📂 Repository Structure](#-repository-structure)
- [🚀 Quick Start & Deployment Guide](#-quick-start--deployment-guide)
  - [1. Using Remix IDE](#1-using-remix-ide-recommended)
  - [2. Using Hardhat / Foundry](#2-using-hardhat--foundry)
- [🎯 Challenge Progress Tracker](#-challenge-progress-tracker)
- [👨‍💻 Author & License](#-author--license)

---

## 📖 About The Challenge

Welcome to **30 Days of Smart Contracts**! This repository tracks a progressive 30-day journey of mastering **Solidity** and **Web3 protocol development**. 

Every contract is built with precision—starting from fundamental state storage to complex real-world decentralized protocols including **Time-Weighted Token Staking**, **Automated Faucets**, **ERC-721 NFTs & Marketplaces**, **DAO Governance & Multi-Sig Wallets**, **Chainlink Price Feeds & VRF v2.5 Verifiable Lotteries**, **Escrows**, **Proxy Upgradeability**, **Gas Optimization**, **Reentrancy-Protected Vaults**, **Collateralized Lending & Borrowing**, **ERC-20 Yield Farming**, **ERC-3156 Atomic Flash Loans**, and an **End-to-End Mini DeFi Protocol**.

---

## ⚡ Tech Stack & Tools

| Component | Technology | Description |
| :--- | :--- | :--- |
| **Language** | **Solidity `^0.8.20` / `^0.8.24`** | Primary smart contract programming language |
| **Standards** | **ERC-20 & ERC-721** | Standardized fungible and non-fungible (NFT) token interfaces |
| **Security** | **OpenZeppelin Contracts** | Industry-standard secure contract libraries (`Ownable`, `Pausable`, `ReentrancyGuard`, `SafeERC20`, `Math`, `ERC721URIStorage`) |
| **Oracles & VRF** | **Chainlink Contracts** | Decentralized Price Feeds (`AggregatorV3Interface`) & Verifiable Randomness (`VRFConsumerBaseV2Plus`) |
| **Execution Environment** | **EVM (Ethereum Virtual Machine)** | Ethereum Mainnet, Testnets (Sepolia), L2s (Arbitrum, Optimism, Polygon) |
| **Dev Tooling** | **Remix IDE / Hardhat / Foundry** | Smart contract compilation, testing, and deployment |

---

## 📊 Smart Contract Index

The table below catalogs the smart contracts included in this repository:

| Day | Contract Name | Source File | Core Topics & Key Features | Complexity |
| :-: | :--- | :--- | :--- | :-: |
| **01** | **Hello World** | [`Contract 1-HelloWorld.sol`](./Contract%201-HelloWorld.sol) | State Variables, Public Getters, Memory Strings | 🌱 Beginner |
| **02** | **Counter Contract** | [`Contract 2 - CounterContract.sol`](./Contract%202%20-%20CounterContract.sol) | State Mutation, Integer Arithmetic, Value Resets | 🌱 Beginner |
| **03** | **Simple Storage** | [`Contract 3-SimpleStorage.sol`](./Contract%203-SimpleStorage.sol) | Structs, Dynamic Arrays, Key-Value Mappings | 🌱 Beginner |
| **04** | **Ether Wallet** | [`Contract 4-EtherWallet.sol`](./Contract%204-EtherWallet.sol) | `payable` Functions, Balance Tracking, Native ETH Transfers | 🌱 Beginner |
| **05** | **Ownable Access Control** | [`Contract 5-OwnableContract.sol`](./Contract%205-OwnableContract.sol) | Custom Modifiers (`onlyOwner`), Role Access, Ownership Transfer | 🌿 Intermediate |
| **06** | **Simple Voting System** | [`Contract 6-SimpleVotingContract.sol`](./Contract%206-SimpleVotingContract.sol) | Address Tracking, Sybil Guard Mappings, Vote Tallying | 🌿 Intermediate |
| **07** | **Time-Locked Wallet** | [`Contract 7-TimeLockedWallet.sol`](./Contract%207-TimeLockedWallet.sol) | `block.timestamp` Guards, Timelock Escrow Releases | 🌿 Intermediate |
| **08** | **Escrow Contract** | [`Contract 8-EscrowContract.sol`](./Contract%208-EscrowContract.sol) | 3-Party Escrow (Buyer, Seller, Arbiter), Approvals & Refunds | 🌿 Intermediate |
| **09** | **Crowdfunding Campaign** | [`Contract 9 – CrowdFundingContract.sol`](./Contract%209%20%E2%80%93%20CrowdFundingContract.sol) | Campaign Timelines, Goal Validation, Contributor Refunds | 🌿 Intermediate |
| **10** | **EVM Event Logger** | [`Contract 10-EventLoggerContract.sol`](./Contract%2010-EventLoggerContract.sol) | EVM Events (`indexed` topics), Off-Chain Telemetry | 🌿 Intermediate |
| **11** | **ERC-20 Token (From Scratch)** | [`Contract 11- ERC20 token.sol`](./Contract%2011-%20ERC20%20token.sol) | Custom ERC-20 (`totalSupply`, `balanceOf`, `allowance`, `transferFrom`) | ⚡ Advanced |
| **12** | **ERC-20 Token (OpenZeppelin)** | [`Contract 12-ERC20 part2.sol`](./Contract%2012-ERC20%20part2.sol) | Standard OpenZeppelin Implementation, Decimals & Initial Supply | 🌿 Intermediate |
| **13** | **Token Faucet** | [`Contract 13-TokenFaucet.sol`](./Contract%2013-TokenFaucet.sol) | `IERC20` Interface Interactions, Rate-Limiting Cooldowns (`1 hours`) | ⚡ Advanced |
| **14** | **Simple Token Staking** | [`Contract 14-StakingContract.sol`](./Contract%2014-StakingContract.sol) | Time-Weighted Yield Calculations, Staking Balances & Rewards | ⚡ Advanced |
| **15** | **Subscription Payment** | [`Contract 15-SubscriptionPaymentContract.sol`](./Contract%2015-SubscriptionPaymentContract.sol) | Recurring Web3 Payments, Expiry Math, Renewal Logic | ⚡ Advanced |
| **16** | **ERC-721 NFT Contract** | [`Contract 16-ERC721NFTContract.sol`](./Contract%2016-ERC721NFTContract.sol) | OpenZeppelin `ERC721`, `Ownable`, `_safeMint`, Sequential Token IDs | 🌿 Intermediate |
| **17** | **NFT Minting + Metadata** | [`Contract 17-NFT Minting+ Metadata.sol`](./Contract%2017-NFT%20Minting%2B%20Metadata.sol) | `ERC721URIStorage`, On-Chain `tokenURI` Metadata Binding, Owner-Gated Minting | 🌿 Intermediate |
| **18** | **NFT Marketplace (Fixed Price)** | [`Contract 18-NFT Marketplace(fixed price).sol`](./Contract%2018-NFT%20Marketplace%28fixed%20price%29.sol) | `IERC721` Approvals, Fixed-Price Listings, Listing Cancellation, Atomic NFT Purchase | ⚡ Advanced |
| **19** | **DAO Voting** | [`Contract 19-DAO Voting(proposal + vote).sol`](./Contract%2019-DAO%20Voting%28proposal%20%2B%20vote%29.sol) | On-Chain Proposals, Duplicate-Vote Prevention (`hasVoted`), Proposal Queries | 🌿 Intermediate |
| **20** | **Multi-Sig Wallet** | [`Contract 20-MultiSigWallet.sol`](./Contract%2020-MultiSigWallet.sol) | M-of-N Owner Approvals, Transaction Submission, Quorum Execution | ⚡ Advanced |
| **21** | **Price Feed Oracle (Chainlink)** | [`Contract 21 – Price Feed Oracle (Chainlink).sol`](./Contract%2021%20%E2%80%93%20Price%20Feed%20Oracle%20%28Chainlink%29.sol) | Multi-Asset Price Feeds, Decimals Normalization (18 decimals), Heartbeat & Stale Checks, Pausable | ⚡ Advanced |
| **22** | **Lottery Contract (Randomness)** | [`Contract 22 – Lottery Contract (with randomness).sol`](./Contract%2022%20%E2%80%93%20Lottery%20Contract%20%28with%20randomness%29.sol) | Verifiable Randomness (Chainlink VRF v2.5), Round Lifecycle, Pull-Payment Pattern, Protocol Fees | ⚡ Advanced |
| **23** | **Escrow with Dispute** | [`Contract 23-EscrowWithDispute.sol`](./Contract%2023-EscrowWithDispute.sol) | State Machine (`AWAITING_PAYMENT`, `DISPUTED`), Arbiter Dispute Resolution, Refund/Release Flows | ⚡ Advanced |
| **24** | **Upgradeable Contract (Proxy Pattern)** | [`Contract 24-Upgradeable Contract (Proxy pattern)`](./Contract%2024-Upgradeable%20Contract%20%28Proxy%20pattern%29) | Storage-Aligned Logic Contracts (`LogicV1`, `LogicV2`), Upgradeable Business Logic | ⚡ Advanced |
| **25** | **Gas Optimization Techniques** | [`Contract 25-Gas Optimization Techniques Contract.sol`](./Contract%2025-Gas%20Optimization%20Techniques%20Contract.sol) | `constant` & `immutable`, `calldata`, Storage Caching, `unchecked` Loop Increments | ⚡ Advanced |
| **26** | **Reentrancy-Protected Vault** | [`Contract 26 – Reentrancy-Protected Vault.sol`](./Contract%2026%20%E2%80%93%20Reentrancy-Protected%20Vault.sol) | `ReentrancyGuard`, Checks-Effects-Interactions, Deposit-Only Pause, Forced-ETH Surplus Recovery | ⚡ Advanced |
| **27** | **Lending & Borrowing (Basic DeFi)** | [`Contract 27 – Lending & Borrowing (basic DeFi).sol`](./Contract%2027%20%E2%80%93%20Lending%20%26%20Borrowing%20%28basic%20DeFi%29.sol) | Collateralized Debt, RAY Borrow Index Accrual, LTV & Health Factor, Bonus Liquidations | ⚡ Advanced |
| **28** | **Yield Farming Contract** | [`Contract 28 – Yield Farming Contract.sol`](./Contract%2028%20%E2%80%93%20Yield%20Farming%20Contract.sol) | Reward-Per-Token Emissions, Dynamic Reward Schedules, `exit` & `emergencyWithdraw` | ⚡ Advanced |
| **29** | **Flash Loan Concept Contract** | [`Contract 29 – Flash Loan Concept Contract`](./Contract%2029%20%E2%80%93%20Flash%20Loan%20Concept%20Contract) | ERC-3156-Style Atomic Flash Loans (`FlashLoanProvider`, `FlashLoanReceiver`), Callback Verification & Fee Collection | ⚡ Advanced |
| **30** | **Mini DeFi Protocol** | [`Contract 30 – Mini DeFi Protocol.sol`](./Contract%2030%20%E2%80%93%20Mini%20DeFi%20Protocol.sol) | Unified Lending, Yield-Bearing Pool Shares, Borrow Index Accrual, `healthFactor` & Liquidations | ⚡ Advanced |

---

## 🧠 Core Concepts Covered

> [!NOTE]
> Below are the core technical building blocks demonstrated across the smart contracts:

### 🛡️ 1. Access Control & Authorization
- **Custom Modifiers**: Restricting executive operations using custom modifiers (e.g. `onlyOwner`).
- **OpenZeppelin Ownable & Pausable**: Standardized ownership control and emergency circuit-breaker mechanisms (`whenNotPaused`).
- **Zero-Address Guard**: Protecting smart contracts against unintended ownership transfers to `address(0)`.

### 💸 2. Native ETH & Token Economics
- **Payable Receivers**: Accepting native Ether deposits safely in smart contracts.
- **ERC-20 Standard**: Implementing standard token transfers, allowances, and third-party delegated spending (`transferFrom`).
- **Interface Abstractions**: Interacting dynamically with deployed tokens via standard interfaces (`IERC20`, `IERC721`).

### ⏳ 3. Time-Lock & Yield Mechanics
- **Timestamp Validation**: Utilizing `block.timestamp` to lock funds and set strict campaign deadlines.
- **Dynamic Yield Calculations**: Calculating earned yield over time: `reward = (time * rate * balance) / 1e18`.
- **Cooldown Rate-Limiting**: Enforcing claiming delays in faucets to mitigate abuse.

### 📡 4. EVM Events & Off-Chain Indexing
- **Indexed Logging**: Emitting EVM events (`Deposit`, `Withdraw`, `MessageLogged`, `TicketPurchased`, `WinnerSelected`, `Deposited`, `Withdrawn`) with `indexed` parameters for seamless integration with off-chain indexers like The Graph.

### ⚖️ 5. State Machines & Multi-Party Arbitration
- **State Transition Management**: Utilizing explicit `enum` states (`AWAITING_PAYMENT`, `AWAITING_DELIVERY`, `DISPUTED`, `COMPLETE`, `REFUNDED`) to restrict operations and manage contract lifecycle.
- **Third-Party Dispute Resolution**: Empowering neutral arbiters to settle disputes and decide final funds disbursement between buyer and seller.

### 🔮 6. Oracles & Decimals Normalization
- **Chainlink AggregatorV3Interface**: Fetching real-time off-chain price data securely on-chain.
- **Decimals Normalization**: Scaling non-standard price decimals (e.g., 8-decimal USD pairs) dynamically to standard 18-decimal fixed-point precision.
- **Staleness & Sanity Validation**: Enforcing maximum data staleness thresholds (`maxPriceAge`) and positive price checks to guard against stale or malicious oracle responses.

### 🎲 7. Verifiable Randomness & Chainlink VRF v2.5
- **Chainlink VRF v2.5 Consumer**: Requesting and receiving provably fair, cryptographically secure pseudo-random words using `s_vrfCoordinator.requestRandomWords`.
- **Two-Step Randomness Workflow**: Requesting random words in `requestWinner` and asynchronous callback verification in `fulfillRandomWords`.
- **Pull Over Push (Withdrawal Pattern)**: Implementing `pendingWithdrawals` with `ReentrancyGuard` to prevent denial-of-service (DoS) during prize distribution and fee transfers.

### 🖼️ 8. NFTs, Marketplaces & Governance
- **ERC-721 & Metadata**: Safe NFT minting (`_safeMint`) and URI metadata attachment via `ERC721URIStorage`.
- **Fixed-Price NFT Marketplace**: Trustless listing, approval verification (`getApproved`), atomic ETH-for-NFT settlement, and cancellation.
- **DAO & Multi-Sig Coordination**: On-chain proposal voting with duplicate-vote guards and M-of-N multi-signature transaction approvals.

### 🔒 9. Reentrancy Defense, Upgradeability & Gas Optimization
- **Defense-in-Depth Reentrancy Protection**: Combining OpenZeppelin `ReentrancyGuard` (`nonReentrant`) with strict **Checks-Effects-Interactions** ordering and low-level `.call{value: ...}("")` handling.
- **Liability-Safe Accounting**: Separating user liabilities (`totalDeposits`) from forced ETH balances to allow safe surplus recovery (`recoverSurplus`) and keeping withdrawals open even when deposits are paused.
- **Proxy Upgradeability & Gas Efficiency**: Preserving storage layout across `LogicV1`/`LogicV2` upgrades and reducing gas via `constant`, `immutable`, `calldata`, storage caching, and `unchecked` increments.

### 🌾 10. DeFi Lending Markets, Yield Farming, Flash Loans & Mini DeFi Protocol
- **Collateralized Lending & Liquidations**: Share-based lending pools (`supply`/`withdrawSupply`), RAY-scaled global `borrowIndex` interest accrual, oracle-priced LTV and health factor checks (`getHealthFactor`), and bonus-incentivized liquidations (`liquidate`).
- **Time-Based Yield Farming**: Reward-per-token emission accounting (`rewardPerTokenStored`), dynamic period funding with leftover reward rollovers (`notifyRewardAmount`), combined `exit` claims, reward-forfeiting `emergencyWithdraw`, and unrelated token recovery (`recoverToken`).
- **Atomic Flash Loans (ERC-3156 Pattern)**: Uncollateralized single-transaction liquidity via `FlashLoanProvider` and `FlashLoanReceiver`, featuring `onFlashLoan` callback execution, `CALLBACK_SUCCESS` hash validation, ceiling-rounded fee calculation (`flashFee`), and balance-verified principal + fee repayment.
- **Unified Mini DeFi Protocol (`MiniDeFiProtocol`)**: Combines lender share appreciation from accrued borrower interest (`totalAssets` = pool liquidity + `totalDebt`), collateralized borrowing and repayment, oracle-validated `healthFactor` risk checks, and bonus-incentivized liquidations in a single capstone contract.

---

## 📂 Repository Structure

```text
30-Days-of-Smart-Contracts/
├── Contract 1-HelloWorld.sol                           # Day 01: Basics & State Variables
├── Contract 2 - CounterContract.sol                    # Day 02: State Mutation
├── Contract 3-SimpleStorage.sol                        # Day 03: Structs & Mappings
├── Contract 4-EtherWallet.sol                          # Day 04: Native ETH Management
├── Contract 5-OwnableContract.sol                      # Day 05: Ownership Modifiers
├── Contract 6-SimpleVotingContract.sol                 # Day 06: Mappings & Voting Logic
├── Contract 7-TimeLockedWallet.sol                     # Day 07: Timelocks & Timestamps
├── Contract 8-EscrowContract.sol                       # Day 08: 3-Party Escrow Protocol
├── Contract 9 – CrowdFundingContract.sol               # Day 09: Crowdfunding & Refunds
├── Contract 10-EventLoggerContract.sol                 # Day 10: EVM Events & Indexing
├── Contract 11- ERC20 token.sol                        # Day 11: Custom ERC-20 Standard
├── Contract 12-ERC20 part2.sol                         # Day 12: OpenZeppelin ERC-20 Standard
├── Contract 13-TokenFaucet.sol                         # Day 13: Rate-Limited ERC-20 Faucet
├── Contract 14-StakingContract.sol                     # Day 14: Yield Staking Engine
├── Contract 15-SubscriptionPaymentContract.sol         # Day 15: Subscription Manager
├── Contract 16-ERC721NFTContract.sol                   # Day 16: ERC-721 NFT Collection
├── Contract 17-NFT Minting+ Metadata.sol               # Day 17: ERC-721 URI Metadata Minting
├── Contract 18-NFT Marketplace(fixed price).sol        # Day 18: Fixed-Price NFT Marketplace
├── Contract 19-DAO Voting(proposal + vote).sol         # Day 19: DAO Proposals & Voting
├── Contract 20-MultiSigWallet.sol                      # Day 20: M-of-N Multi-Sig Wallet
├── Contract 21 – Price Feed Oracle (Chainlink).sol     # Day 21: Multi-Asset Oracle & Normalization
├── Contract 22 – Lottery Contract (with randomness).sol # Day 22: VRF v2.5 Verifiable Lottery
├── Contract 23-EscrowWithDispute.sol                   # Day 23: Escrow with Dispute Resolution
├── Contract 24-Upgradeable Contract (Proxy pattern)/   # Day 24: Proxy Logic Upgradeability
│   ├── Logic V1.sol
│   └── UpdatedLogic(V2).sol
├── Contract 25-Gas Optimization Techniques Contract.sol # Day 25: Gas Optimization Patterns
├── Contract 26 – Reentrancy-Protected Vault.sol        # Day 26: Reentrancy-Protected ETH Vault
├── Contract 27 – Lending & Borrowing (basic DeFi).sol  # Day 27: Collateralized Lending Market
├── Contract 28 – Yield Farming Contract.sol            # Day 28: ERC-20 Yield Farming Pool
├── Contract 29 – Flash Loan Concept Contract/        # Day 29: Atomic Flash Loans (ERC-3156)
│   ├── FlashLoanProvider.sol
│   └── FlashLoanReceiver.sol
├── Contract 30 – Mini DeFi Protocol.sol               # Day 30: Unified Mini DeFi Protocol
├── LICENSE                                             # MIT License
└── README.md                                           # Project Documentation
```

---

## 🚀 Quick Start & Deployment Guide

### 1. Using Remix IDE (Recommended)
1. Open [Remix IDE](https://remix.ethereum.org/).
2. Create a new file under `contracts/` and copy the desired contract code.
3. Select compiler version `^0.8.20` or `^0.8.24` in the **Solidity Compiler** tab.
4. Click **Compile**.
5. Switch to **Deploy & Run Transactions**, select **Injected Provider (MetaMask)** or **Remix VM**, and click **Deploy**.

### 2. Using Hardhat / Foundry

#### Compile with Hardhat:
```bash
npm install --save-dev hardhat @openzeppelin/contracts @chainlink/contracts
npx hardhat compile
```

#### Compile with Foundry:
```bash
forge build
```

---

## 🎯 Challenge Progress Tracker

- [x] **Day 01**: Hello World Contract
- [x] **Day 02**: Counter Contract
- [x] **Day 03**: Simple Storage (Structs & Mappings)
- [x] **Day 04**: Ether Wallet
- [x] **Day 05**: Ownable Access Control
- [x] **Day 06**: Simple Voting System
- [x] **Day 07**: Time-Locked Wallet
- [x] **Day 08**: Escrow Contract
- [x] **Day 09**: Crowdfunding Campaign
- [x] **Day 10**: EVM Event Logger
- [x] **Day 11**: Custom ERC-20 Token
- [x] **Day 12**: OpenZeppelin ERC-20 Token
- [x] **Day 13**: Token Faucet
- [x] **Day 14**: Token Staking Contract
- [x] **Day 15**: Subscription Payment Contract
- [x] **Day 16**: ERC-721 NFT Contract
- [x] **Day 17**: NFT Minting + Metadata
- [x] **Day 18**: NFT Marketplace (Fixed Price)
- [x] **Day 19**: DAO Voting (Proposal + Vote)
- [x] **Day 20**: Multi-Sig Wallet
- [x] **Day 21**: Price Feed Oracle (Chainlink)
- [x] **Day 22**: Lottery Contract (with randomness)
- [x] **Day 23**: Escrow with Dispute Resolution
- [x] **Day 24**: Upgradeable Contract (Proxy Pattern)
- [x] **Day 25**: Gas Optimization Techniques
- [x] **Day 26**: Reentrancy-Protected Vault
- [x] **Day 27**: Lending & Borrowing (Basic DeFi)
- [x] **Day 28**: Yield Farming Contract
- [x] **Day 29**: Flash Loan Concept Contract
- [x] **Day 30**: Mini DeFi Protocol 🎉

---

## 👨‍💻 Author & License

Developed with ❤️ by **Harsh Jeswani**.

This repository is released under the **MIT License** - see the [LICENSE](./LICENSE) file for details.

---

<div align="center">
  <sub>Built for the Web3 Developer Ecosystem • 2026</sub>
</div>
