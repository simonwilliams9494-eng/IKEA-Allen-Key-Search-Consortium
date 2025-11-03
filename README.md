# IKEA Allen Key Search Consortium

A blockchain-based federated hunt system for tracking and managing Allen keys (hex keys) that you swore you saved in a safe place.

## Overview

The IKEA Allen Key Search Consortium is a decentralized smart contract system built on the Stacks blockchain using Clarity. This project addresses the universal problem of Allen key management through two core contracts that work together to maintain a registry of duplicated keys and interpret assembly instructions.

## Description

Federated hunt for the one hex key you swore you saved in a safe place.

## Core Features

### Allen Key Duplication Registry
- **Purpose**: Ensures you own 14 keys, none of which fit the current bolt
- **Functionality**: 
  - Register and track Allen keys by size and owner
  - Maintain duplication records across the network
  - Query key availability and ownership
  - Track key usage history

### Instruction Pictogram Interpreter
- **Purpose**: Converts smug stick-figure diagrams into actionable ambiguity
- **Functionality**:
  - Store and retrieve assembly instruction data
  - Link instructions to specific Allen key requirements
  - Decode pictogram sequences
  - Generate human-readable assembly steps

## Smart Contracts

### 1. allen-key-duplication-registry.clar
Manages the comprehensive registry of Allen keys, ensuring proper duplication tracking and ownership validation.

### 2. instruction-pictogram-interpreter.clar
Handles the interpretation and storage of IKEA-style assembly instructions, converting visual guides into blockchain-stored data.

## Technical Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Framework**: Clarinet
- **Architecture**: Two independent contracts (no cross-contract calls)

## Development

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Git

### Setup
```bash
# Clone the repository
git clone <repository-url>
cd IKEA-Allen-Key-Search-Consortium

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Project Structure
```
.
├── contracts/
│   ├── allen-key-duplication-registry.clar
│   └── instruction-pictogram-interpreter.clar
├── tests/
├── settings/
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Run the test suite with:
```bash
clarinet test
```

## Deployment

Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

## Use Cases

1. **Home Assembly Projects**: Track which Allen keys you actually own versus which ones you need
2. **Tool Sharing Communities**: Federated registry for community tool libraries
3. **Manufacturing**: Instruction verification and tool requirement tracking
4. **Education**: Teaching blockchain concepts through relatable scenarios

## Contributing

Contributions are welcome! Please follow the standard Git workflow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Submit a pull request

## License

MIT License

## Acknowledgments

Inspired by the universal frustration of IKEA furniture assembly and the perpetual mystery of disappearing Allen keys.

---

**Note**: This is a blockchain demonstration project. While the concept is humorous, the implementation showcases real smart contract development patterns and best practices.
