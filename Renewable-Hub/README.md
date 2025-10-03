# GreenChain DAO - Decentralized Renewable Energy Investment Platform

## Overview

GreenChain DAO is a blockchain-based platform built on the Stacks blockchain that enables fractional ownership of renewable energy assets. The platform provides transparent governance, automated revenue distribution, and community-driven decision making for investments in solar, wind, hydro, and biomass energy projects.

## Key Features

- **Fractional Ownership**: Purchase shares in renewable energy projects with transparent pricing
- **Automated Revenue Distribution**: Proportional revenue sharing based on share ownership
- **Community Governance**: Vote on asset management proposals with voting power tied to share ownership
- **Performance Tracking**: Monitor energy production, efficiency metrics, and environmental impact
- **Multi-Asset Support**: Invest in solar, wind, hydro, and biomass energy projects

## Core Concepts

### Assets

Each renewable energy project is registered as an asset with the following attributes:
- Unique identifier
- Project name and energy source type
- Share structure (total shares, available shares, price per share)
- Revenue tracking (accumulated revenue, distributed per share)
- Operational status (proposed, active, etc.)
- Geographic coordinates
- Registration and update timestamps

### Share Ownership

Investors can purchase shares in assets and receive:
- Proportional ownership of the energy project
- Voting power for governance decisions
- Rights to claim revenue based on share holdings
- Transparent tracking of investment and returns

### Governance

The platform implements decentralized governance where:
- Shareholders can submit proposals for asset management
- Voting power is proportional to share ownership
- Proposals require quorum and approval thresholds
- Execution delays ensure transparency and security

## Contract Configuration

### Constants

- **Minimum Investment Threshold**: 1,000,000 microSTX
- **Share Calculation Precision**: 1,000,000 (for percentage calculations)
- **Governance Approval Threshold**: 75%
- **Maintenance Check Interval**: 144 blocks
- **Maximum Asset Identifier**: 1,000,000

### Default Governance Parameters

- **Required Quorum**: 50%
- **Voting Window**: 144 blocks
- **Required Approval**: 75%
- **Execution Delay**: 72 blocks

## Public Functions

### create-new-renewable-asset

Registers a new renewable energy asset on the platform.

**Parameters:**
- `project-name`: (string-ascii 50) - Name of the project
- `energy-source-type`: (string-ascii 20) - Type: "solar", "wind", "hydro", or "biomass"
- `total-shares-to-issue`: uint - Total number of shares to create
- `price-per-share`: uint - Price per share in microSTX
- `latitude-coordinate`: int - Geographic latitude
- `longitude-coordinate`: int - Geographic longitude

**Returns:** Asset identifier on success

**Requirements:**
- Valid asset name (1-50 characters)
- Supported energy type
- Positive share count and price
- Total investment value meets minimum threshold

### acquire-investment-shares

Allows investors to purchase shares in an active asset.

**Parameters:**
- `asset-identifier`: uint - ID of the asset
- `shares-to-purchase`: uint - Number of shares to buy

**Returns:** true on successful purchase

**Requirements:**
- Valid asset ID
- Asset must be in "active" status
- Sufficient shares available
- Positive share quantity
- STX transfer successful

### allocate-revenue-to-asset

Distributes revenue from energy production to an asset (administrator only).

**Parameters:**
- `asset-identifier`: uint - ID of the asset
- `revenue-amount`: uint - Revenue to distribute in microSTX

**Returns:** true on successful allocation

**Requirements:**
- Must be called by contract administrator
- Valid asset ID
- Positive revenue amount

### submit-governance-proposal

Creates a new proposal for community voting.

**Parameters:**
- `asset-identifier`: uint - ID of the asset
- `proposal-type`: (string-ascii 20) - Category of proposal
- `description-text`: (string-ascii 500) - Detailed description
- `funding-amount-requested`: uint - Funding requested (0 if none)

**Returns:** Proposal identifier on success

**Requirements:**
- Valid asset ID
- Valid proposal category and description
- Proposer must own at least 5% voting power
- Proposer must be a shareholder

## Read-Only Functions

### fetch-asset-information

Retrieves complete details for a renewable energy asset.

**Parameters:**
- `asset-identifier`: uint

**Returns:** Asset record or none

### fetch-investor-holdings

Retrieves investor's ownership details for a specific asset.

**Parameters:**
- `asset-identifier`: uint
- `investor-address`: principal

**Returns:** Holdings record or none

### fetch-performance-metrics

Retrieves performance and operational data for an asset.

**Parameters:**
- `asset-identifier`: uint

**Returns:** Performance metrics or none

### fetch-governance-configuration

Retrieves governance parameters for an asset.

**Parameters:**
- `asset-identifier`: uint

**Returns:** Governance configuration or none

### fetch-proposal-information

Retrieves details for a specific governance proposal.

**Parameters:**
- `asset-identifier`: uint
- `proposal-identifier`: uint

**Returns:** Proposal record or none

## Error Codes

| Code | Description |
|------|-------------|
| 401 | Unauthorized access |
| 402 | Asset already exists |
| 403 | Invalid investment amount |
| 404 | Asset not found |
| 405 | Insufficient share balance |
| 406 | Transfer operation failed |
| 407 | Record not found |
| 408 | Invalid asset name |
| 409 | Unsupported asset type |
| 410 | Invalid recipient address |
| 411 | Self-transfer prohibited |
| 412 | Zero share quantity |
| 413 | Proposal still active |
| 414 | Proposal voting expired |
| 415 | Already cast vote |
| 416 | Invalid asset status |
| 417 | Quorum not reached |
| 418 | Invalid asset ID |
| 419 | Invalid proposal category |
| 420 | Invalid proposal details |
| 421 | Invalid requested funds |

## Data Structures

### Asset Record
- Project metadata (name, type)
- Share structure and pricing
- Revenue tracking
- Operational status
- Geographic location
- Timestamps

### Investor Holdings
- Share count
- Revenue claimed
- Last claim block
- Voting power

### Performance Data
- Energy production metrics
- Operating hours
- Maintenance costs
- Efficiency percentage
- Carbon offset
- ROI tracking

### Governance Proposal
- Proposer information
- Proposal details
- Vote counts
- Status and deadlines
- Quorum status

## Security Considerations

- Only the contract administrator can allocate revenue
- Proposals require minimum voting power to prevent spam
- Asset validation ensures data integrity
- Transfer protections prevent self-transfers and invalid operations
- Voting power automatically calculated based on ownership

## Development and Deployment

This contract is written in Clarity for the Stacks blockchain. Deploy using the Stacks CLI or supported development tools.

### Prerequisites
- Stacks blockchain node access
- Clarity development environment
- STX tokens for transactions