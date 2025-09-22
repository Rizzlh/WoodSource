# WoodSource

A comprehensive supply chain tracking smart contract for timber origin and sustainable forestry verification built on the Stacks blockchain using Clarity.

## Description

WoodSource enables transparent tracking of timber from forest to market, ensuring sustainable practices and verifiable supply chains. The contract provides a complete ecosystem for timber suppliers, processors, and consumers to track and verify the authenticity, sustainability, and chain of custody of timber products.

## Features

- **Supplier Registration & Verification**: Register timber suppliers with comprehensive profile management and verification system
- **Batch Tracking**: Create and track individual timber batches with detailed metadata including species, harvest location, and volume
- **Supply Chain Transfers**: Complete ownership transfer system with location tracking and notes
- **Sustainability Certifications**: Multi-type certification system with expiry dates and validation
- **Audit Records**: Comprehensive audit trail with compliance scoring and recommendations
- **Ownership History**: Track current and historical ownership of timber batches
- **Verification System**: Built-in verification mechanisms for suppliers and certifications

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

- **Suppliers**: Comprehensive supplier profiles with verification status and sustainability scores
- **Timber Batches**: Detailed batch information including species, location, volume, and certification
- **Transfers**: Complete transfer history with timestamps and location data
- **Certifications**: Multi-type certification system with validity tracking
- **Audit Records**: Detailed audit trails with compliance scoring

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WoodSource
```

2. Navigate to the contract directory:
```bash
cd WoodSource_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Register as a Supplier

```clarity
(contract-call? .WoodSource register-supplier
  "Sustainable Timber Co"
  "Pacific Northwest, USA"
  "contact@sustainabletimber.com")
```

### Create a Timber Batch

```clarity
(contract-call? .WoodSource create-timber-batch
  "Douglas Fir"
  u20240115  ; harvest date
  "Oregon Forest Block 42A"
  u500       ; cubic meters
  u4         ; certification level (1-5)
  true)      ; is sustainable
```

### Transfer Batch Ownership

```clarity
(contract-call? .WoodSource transfer-batch
  u1
  'ST1PROCESSOR123
  "Portland Processing Facility"
  "Initial processing stage")
```

### Add Sustainability Certification

```clarity
(contract-call? .WoodSource add-certification
  u1
  "FSC-Certified"
  u20251231  ; expiry date
  "Forest Stewardship Council certification valid until 2025")
```

## Contract Functions Documentation

### Public Functions

#### Supplier Management

- **`register-supplier`**: Register a new timber supplier
  - Parameters: `name`, `location`, `contact`
  - Returns: Supplier ID
  - Access: Any user (once per principal)

- **`verify-supplier`**: Verify a registered supplier
  - Parameters: `supplier-id`, `sustainability-score`
  - Returns: Success boolean
  - Access: Contract owner only

#### Batch Management

- **`create-timber-batch`**: Create a new timber batch
  - Parameters: `tree-species`, `harvest-date`, `forest-location`, `volume-cubic-meters`, `certification-level`, `is-sustainable`
  - Returns: Batch ID
  - Access: Registered suppliers only

- **`transfer-batch`**: Transfer batch ownership
  - Parameters: `batch-id`, `to-owner`, `location`, `notes`
  - Returns: Transfer ID
  - Access: Current batch owner only

#### Certification Management

- **`add-certification`**: Add sustainability certification to a batch
  - Parameters: `batch-id`, `cert-type`, `expiry-date`, `certification-data`
  - Returns: Success boolean
  - Access: Any user

- **`revoke-certification`**: Revoke an existing certification
  - Parameters: `batch-id`, `cert-type`
  - Returns: Success boolean
  - Access: Certification issuer or contract owner

#### Audit Management

- **`add-audit-record`**: Add an audit record to a batch
  - Parameters: `batch-id`, `audit-id`, `findings`, `compliance-score`, `recommendations`
  - Returns: Success boolean
  - Access: Any user

### Read-Only Functions

- **`get-supplier`**: Retrieve supplier information by ID
- **`get-supplier-by-principal`**: Retrieve supplier information by principal address
- **`get-timber-batch`**: Retrieve batch information by ID
- **`get-transfer`**: Retrieve transfer information by ID
- **`get-certification`**: Retrieve certification information
- **`get-audit-record`**: Retrieve audit record information
- **`get-batch-owner`**: Get current owner of a batch
- **`is-sustainably-certified`**: Check if batch is sustainably certified
- **`get-next-supplier-id`**: Get next available supplier ID
- **`get-next-batch-id`**: Get next available batch ID
- **`get-next-transfer-id`**: Get next available transfer ID
- **`get-contract-owner`**: Get contract owner address

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Test functions:
```clarity
(contract-call? .WoodSource register-supplier "Test Supplier" "Test Location" "test@example.com")
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls

- **Contract Owner**: Can verify suppliers and revoke any certification
- **Suppliers**: Can only create batches after registration
- **Batch Owners**: Can only transfer batches they own
- **Certification Issuers**: Can revoke their own certifications

### Data Validation

- Certification levels are limited to 1-5 scale
- Compliance scores are limited to 0-100 scale
- Suppliers can only register once per principal
- Batch ownership transfers require current owner authorization

### Best Practices

1. **Verify Suppliers**: Always verify suppliers before accepting their timber batches
2. **Regular Audits**: Implement regular audit schedules for compliance monitoring
3. **Certification Expiry**: Monitor certification expiry dates and renew as needed
4. **Transfer Documentation**: Include detailed notes and location data for all transfers
5. **Multi-signature**: Consider implementing multi-signature requirements for high-value transfers

### Error Handling

The contract implements comprehensive error handling with specific error codes:

- `ERR-UNAUTHORIZED (u100)`: Insufficient permissions
- `ERR-NOT-FOUND (u101)`: Resource not found
- `ERR-ALREADY-EXISTS (u102)`: Resource already exists
- `ERR-INVALID-BATCH (u103)`: Invalid batch reference
- `ERR-INVALID-CERTIFICATION (u104)`: Invalid certification parameters
- `ERR-TRANSFER-FAILED (u105)`: Transfer operation failed

## Testing

Run the test suite:
```bash
npm test
```

Tests are located in `tests/WoodSource.test.ts` and cover all major contract functionality including edge cases and error conditions.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the GitHub repository or contact the development team.