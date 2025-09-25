# Music Royalty Distribution System

## Overview

An automated music royalty distribution system built on the Stacks blockchain that enables transparent and programmable distribution of music streaming royalties to artists, producers, and rights holders. This system ensures fair compensation based on predefined splits and smart contract automation.

## Features

### 🎵 Automated Royalty Distribution
- **Smart Contract Automation**: Automatically distribute royalties based on predefined percentage splits
- **Multi-stakeholder Support**: Support for artists, producers, songwriters, and rights holders
- **Real-time Processing**: Instant distribution when royalty payments are received
- **Transparent Tracking**: Full blockchain-based audit trail of all distributions

### 💰 Flexible Payment Structures
- **Percentage-based Splits**: Define custom percentage allocations for each stakeholder
- **Minimum Thresholds**: Set minimum payout amounts to reduce transaction costs
- **Multiple Revenue Streams**: Handle different types of royalty income (streaming, licensing, etc.)
- **Currency Flexibility**: Support for STX and other compatible tokens

### 🔒 Security & Trust
- **Immutable Contracts**: Smart contract logic ensures consistent execution
- **Multi-signature Support**: Optional multi-sig controls for high-value distributions
- **Access Controls**: Role-based permissions for contract management
- **Dispute Resolution**: Built-in mechanisms for handling payment disputes

## Architecture

### Smart Contracts

#### `royalty-splitter.clar`
The core contract that handles royalty distribution logic:
- Manages stakeholder registrations and their respective splits
- Processes incoming royalty payments
- Executes automatic distribution based on predefined rules
- Maintains comprehensive payment history and audit trails

### Key Components

1. **Stakeholder Management**: Register and manage rights holders with their percentage allocations
2. **Payment Processing**: Handle incoming royalty payments and trigger distributions
3. **Split Calculation**: Mathematical precision in calculating individual payouts
4. **History Tracking**: Comprehensive logging of all transactions and distributions

## Use Cases

### Independent Artists
- Set up automatic splits between band members
- Include producers and collaborators in revenue sharing
- Transparent royalty distribution for all parties

### Record Labels
- Manage complex multi-artist royalty structures
- Automate payments to artists, producers, and songwriters
- Reduce administrative overhead and payment delays

### Music Producers
- Ensure timely payment for production work
- Transparent tracking of royalty performance
- Direct blockchain-based payments without intermediaries

### Rights Management Organizations
- Streamline collective rights management
- Provide transparency to rights holders
- Reduce processing costs and payment delays

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) for local development
- [Stacks Wallet](https://wallet.hiro.so/) for blockchain interactions
- Basic understanding of Clarity smart contracts

### Development Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/mercyjonathan2407/music-royalty-distribution.git
   cd music-royalty-distribution
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Run tests**
   ```bash
   clarinet test
   ```

4. **Check contract syntax**
   ```bash
   clarinet check
   ```

### Deployment

1. **Deploy to Devnet**
   ```bash
   clarinet integrate
   ```

2. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

## Contract Interface

### Core Functions

#### `register-stakeholder`
Register a new stakeholder with their royalty percentage
- **Parameters**: `stakeholder` (principal), `percentage` (uint)
- **Returns**: Success/error response
- **Access**: Contract owner only

#### `distribute-royalties`
Process and distribute incoming royalty payment
- **Parameters**: `amount` (uint), `currency` (asset)
- **Returns**: Distribution results
- **Access**: Authorized distributors

#### `get-stakeholder-info`
Retrieve information about a registered stakeholder
- **Parameters**: `stakeholder` (principal)
- **Returns**: Stakeholder details and percentage
- **Access**: Public read-only

#### `get-payment-history`
Access historical payment and distribution data
- **Parameters**: `limit` (uint), `offset` (uint)
- **Returns**: Transaction history
- **Access**: Public read-only

## Security Considerations

### Access Control
- Contract ownership verification for sensitive operations
- Role-based permissions for different user types
- Multi-signature requirements for high-value operations

### Input Validation
- Comprehensive validation of all input parameters
- Percentage validation to ensure total allocations don't exceed 100%
- Principal verification for all stakeholder operations

### Error Handling
- Graceful handling of insufficient balances
- Clear error messages for failed operations
- Rollback mechanisms for partial failures

## Testing

### Unit Tests
Comprehensive test coverage including:
- Stakeholder registration and management
- Royalty calculation accuracy
- Distribution logic validation
- Error condition handling
- Edge case scenarios

### Integration Tests
End-to-end testing scenarios:
- Complete royalty distribution workflows
- Multi-stakeholder payment scenarios
- Error recovery and rollback testing
- Performance under various load conditions

## Contributing

We welcome contributions to improve the Music Royalty Distribution System:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit your changes** (`git commit -m 'Add amazing feature'`)
4. **Push to the branch** (`git push origin feature/amazing-feature`)
5. **Open a Pull Request**

### Development Guidelines
- Follow Clarity best practices and conventions
- Include comprehensive tests for new features
- Update documentation for API changes
- Ensure all tests pass before submitting PRs

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support & Community

- **Documentation**: [Full documentation](https://docs.your-domain.com)
- **Issues**: [GitHub Issues](https://github.com/mercyjonathan2407/music-royalty-distribution/issues)
- **Discussions**: [GitHub Discussions](https://github.com/mercyjonathan2407/music-royalty-distribution/discussions)
- **Discord**: [Join our community](https://discord.gg/your-invite)

## Roadmap

### Phase 1: Core Functionality ✅
- [x] Basic royalty splitting
- [x] Stakeholder management
- [x] Payment processing

### Phase 2: Advanced Features 🚧
- [ ] Multi-currency support
- [ ] Advanced split calculations
- [ ] Integration with streaming platforms

### Phase 3: Enterprise Features 📋
- [ ] Bulk payment processing
- [ ] Advanced analytics dashboard
- [ ] API for third-party integrations

---

**Built with ❤️ for the music industry on Stacks blockchain**