# PlanetaryDAO

A decentralized autonomous organization (DAO) built on the Stacks blockchain for coordinating and funding planetary initiatives. PlanetaryDAO enables transparent prioritization of Earth-focused projects through decentralized governance, blockchain-based impact assessment oracles, and transparent treasury distribution mechanisms.

## Overview

PlanetaryDAO provides a governance framework for members to propose, vote on, and fund initiatives that address planetary challenges. The platform integrates impact assessment oracles to verify the environmental and social impact of proposals, ensuring transparency and accountability in fund allocation.

## Features

### Decentralized Governance
- Open membership model allowing anyone to join the DAO
- Weighted voting system based on member voting power
- Quorum-based proposal approval (20% member participation required)
- 51% approval threshold for proposal execution
- Minimum voting period of approximately 24 hours (144 blocks)

### Proposal Management
- Members can submit planetary initiative proposals with detailed descriptions
- Categorized proposals for organized prioritization
- Funding amount specification per proposal
- Impact metrics tracking for accountability
- Transparent voting and execution status

### Impact Assessment Oracles
- Authorized oracle network for independent impact verification
- Multi-dimensional impact tracking:
  - Carbon impact measurement (positive or negative)
  - Biodiversity score assessment
  - Community benefit evaluation
- IPFS integration for detailed assessment documentation
- Oracle reputation scoring system

### Treasury Management
- Transparent fund allocation and distribution
- On-chain tracking of all treasury distributions
- STX-based funding mechanism
- Automatic fund release upon proposal execution
- Complete audit trail for all transactions

## Technical Specifications

### Platform Details
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest

### Governance Parameters
- **Minimum Voting Period**: 144 blocks (approximately 24 hours)
- **Quorum Percentage**: 20% of total members
- **Pass Threshold**: 51% approval required
- **Initial Voting Power**: 1 per member

### Error Codes
- `u100`: Owner-only operation
- `u101`: Not a DAO member
- `u102`: Already a member
- `u103`: Invalid proposal
- `u104`: Already voted on proposal
- `u105`: Proposal not active
- `u106`: Proposal did not pass
- `u107`: Insufficient treasury funds
- `u108`: Unauthorized oracle
- `u109`: Proposal not executable
- `u110`: Invalid amount

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (recommended for testing and deployment scripts)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet/testnet interactions

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PlanetaryDAO
```

2. Navigate to the contract directory:
```bash
cd PlanetaryDAO_contract
```

3. Install dependencies (if using package.json):
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if test files are present):
```bash
clarinet test
```

## Usage Examples

### Joining the DAO

```clarity
;; Join as a member
(contract-call? .PlanetaryDAO join-dao)
```

### Creating a Proposal

```clarity
;; Create a planetary initiative proposal
(contract-call? .PlanetaryDAO create-proposal
    "Reforestation Initiative"
    "Plant 1 million trees in deforested areas to combat climate change and restore biodiversity"
    "Climate Action"
    u1000000  ;; Funding amount in micro-STX
    "Carbon sequestration: 500 tons CO2/year, Biodiversity: 50 species supported"
)
```

### Voting on Proposals

```clarity
;; Vote for a proposal (proposal-id: 1, vote: true)
(contract-call? .PlanetaryDAO vote-on-proposal u1 true)

;; Vote against a proposal
(contract-call? .PlanetaryDAO vote-on-proposal u1 false)
```

### Funding the Treasury

```clarity
;; Add 10 STX to the treasury
(contract-call? .PlanetaryDAO fund-treasury u10000000)
```

### Executing a Passed Proposal

```clarity
;; Execute proposal after voting period ends and it passes
(contract-call? .PlanetaryDAO execute-proposal u1)
```

### Submitting Impact Assessment (Oracle Only)

```clarity
;; Submit impact assessment for a proposal
(contract-call? .PlanetaryDAO submit-impact-assessment
    u1  ;; proposal-id
    500  ;; carbon-impact (positive value)
    u75  ;; biodiversity-score
    u80  ;; community-benefit
    "QmX7Y8Z9..."  ;; IPFS hash for detailed assessment
)
```

### Reading Proposal Status

```clarity
;; Get proposal details
(contract-call? .PlanetaryDAO get-proposal u1)

;; Check if proposal passed
(contract-call? .PlanetaryDAO check-proposal-status u1)

;; Get impact assessment
(contract-call? .PlanetaryDAO get-impact-assessment u1)
```

## Contract Functions Documentation

### Public Functions

#### Membership Functions

**`join-dao`**
- **Description**: Join the DAO as a new member
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Access**: Public
- **Initial State**: Voting power of 1, active status

**`increase-voting-power`**
- **Description**: Increase a member's voting power (owner only)
- **Parameters**:
  - `member` (principal): Member to receive additional power
  - `additional-power` (uint): Amount to increase
- **Returns**: `(response bool uint)`
- **Access**: Owner only

#### Proposal Functions

**`create-proposal`**
- **Description**: Create a new planetary initiative proposal
- **Parameters**:
  - `title` (string-ascii 100): Proposal title
  - `description` (string-utf8 500): Detailed description
  - `category` (string-ascii 50): Initiative category
  - `funding-amount` (uint): Requested funding in micro-STX
  - `impact-metrics` (string-utf8 200): Expected impact metrics
- **Returns**: `(response uint uint)` - Returns new proposal ID
- **Access**: Members only
- **Requirements**: Must be an active member, funding-amount > 0

**`vote-on-proposal`**
- **Description**: Cast a vote on an active proposal
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal
  - `vote-for` (bool): true for approval, false for rejection
- **Returns**: `(response bool uint)`
- **Access**: Members only
- **Requirements**: Proposal must be active, voting period not ended, no double voting

**`execute-proposal`**
- **Description**: Execute a passed proposal and distribute funds
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal to execute
- **Returns**: `(response bool uint)`
- **Access**: Public (after voting period)
- **Requirements**: Voting period ended, quorum met, approval threshold reached, sufficient treasury funds

#### Treasury Functions

**`fund-treasury`**
- **Description**: Add STX funds to the DAO treasury
- **Parameters**:
  - `amount` (uint): Amount in micro-STX
- **Returns**: `(response bool uint)`
- **Access**: Public
- **Requirements**: Amount > 0

#### Oracle Functions

**`authorize-oracle`**
- **Description**: Authorize a principal as an impact assessment oracle
- **Parameters**:
  - `oracle` (principal): Address to authorize
- **Returns**: `(response bool uint)`
- **Access**: Owner only
- **Initial State**: Reputation score of 100

**`submit-impact-assessment`**
- **Description**: Submit impact assessment for a proposal
- **Parameters**:
  - `proposal-id` (uint): Proposal to assess
  - `carbon-impact` (int): Carbon impact (positive or negative)
  - `biodiversity-score` (uint): Biodiversity impact score
  - `community-benefit` (uint): Community benefit score
  - `ipfs-hash` (string-ascii 100): IPFS link to detailed report
- **Returns**: `(response bool uint)`
- **Access**: Authorized oracles only

### Read-Only Functions

**`get-proposal`**
- **Description**: Retrieve proposal details
- **Parameters**: `proposal-id` (uint)
- **Returns**: Optional proposal data

**`get-member`**
- **Description**: Retrieve member details
- **Parameters**: `member` (principal)
- **Returns**: Optional member data

**`get-impact-assessment`**
- **Description**: Retrieve impact assessment for a proposal
- **Parameters**: `proposal-id` (uint)
- **Returns**: Optional assessment data

**`get-oracle`**
- **Description**: Retrieve oracle details
- **Parameters**: `oracle` (principal)
- **Returns**: Optional oracle data

**`get-treasury-balance`**
- **Description**: Get current treasury balance
- **Parameters**: None
- **Returns**: `(response uint uint)`

**`get-member-count`**
- **Description**: Get total number of members
- **Parameters**: None
- **Returns**: `(response uint uint)`

**`get-proposal-count`**
- **Description**: Get total number of proposals
- **Parameters**: None
- **Returns**: `(response uint uint)`

**`check-proposal-status`**
- **Description**: Check if proposal passed and get voting statistics
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response object uint)` - Returns passed status, approval rate, quorum status, and vote counts

**`get-vote`**
- **Description**: Retrieve a specific vote
- **Parameters**:
  - `proposal-id` (uint)
  - `voter` (principal)
- **Returns**: Optional vote data

**`get-distribution`**
- **Description**: Retrieve treasury distribution details
- **Parameters**: `distribution-id` (uint)
- **Returns**: Optional distribution data

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet integrate
```

3. Or deploy manually:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Verify contract integrity:
```bash
clarinet check
```

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. Authorize initial impact assessment oracles:
```clarity
(contract-call? .PlanetaryDAO authorize-oracle 'SP...)
```

2. Fund the initial treasury (optional):
```clarity
(contract-call? .PlanetaryDAO fund-treasury u100000000)
```

3. Verify deployment:
```clarity
(contract-call? .PlanetaryDAO get-treasury-balance)
(contract-call? .PlanetaryDAO get-member-count)
```

## Security Notes

### Access Control
- **Owner Functions**: Only the contract deployer can authorize oracles and increase voting power
- **Member Functions**: Proposal creation and voting require active membership
- **Oracle Functions**: Impact assessments require oracle authorization

### Security Considerations

1. **Double Voting Prevention**: The contract prevents members from voting multiple times on the same proposal

2. **Voting Period Enforcement**: Votes can only be cast during the active voting period (before `voting-ends-at`)

3. **Execution Safeguards**: Proposals can only be executed once, after the voting period ends, and only if quorum and approval thresholds are met

4. **Treasury Protection**: Funds are only released when proposals pass all validation checks

5. **Oracle Authorization**: Only authorized oracles can submit impact assessments, maintaining assessment integrity

6. **Member Verification**: All governance actions require active membership status

### Best Practices

1. **Proposal Review**: Members should thoroughly review proposals, including impact metrics, before voting

2. **Oracle Selection**: Choose reputable and independent oracles to maintain assessment credibility

3. **Treasury Management**: Maintain adequate treasury balance for approved proposals

4. **Voting Participation**: Active participation ensures proper quorum and representative decisions

5. **Impact Verification**: Utilize oracle assessments to verify actual impact against proposed metrics

### Known Limitations

1. **Voting Power Updates**: Voting power changes do not retroactively affect already cast votes

2. **Single Oracle Assessment**: Each proposal can have only one impact assessment (latest overwrites previous)

3. **Fixed Governance Parameters**: Quorum and approval thresholds are set at contract deployment and cannot be changed

4. **No Proposal Cancellation**: Proposals cannot be cancelled once created; they must complete their voting period

### Audit Recommendations

Before mainnet deployment, consider:
- Independent smart contract security audit
- Governance parameter testing under various scenarios
- Oracle authorization process review
- Treasury management stress testing
- Edge case validation for voting calculations

## Contributing

Contributions to improve PlanetaryDAO are welcome. Please ensure:
- Code follows Clarity best practices
- All functions include proper error handling
- Changes are tested thoroughly
- Documentation is updated accordingly

## License

This project's license should be specified by the project maintainers.

## Contact and Support

For questions, issues, or contributions, please refer to the project repository or contact the project maintainers.

---

**Version**: 1.0.0
**Last Updated**: 2026-02-15
