## CryptoBox Smart Contracts

Smart contracts for the CryptoBox mystery box dApp - a decentralized platform for LP NFT distribution through provably fair mystery boxes on Base network.

[![Tests](https://img.shields.io/badge/tests-50%2F50%20passing-success)](./test)
[![Foundry](https://img.shields.io/badge/Built%20with-Foundry-FFDB1C.svg)](https://getfoundry.sh/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)

## Features

- **Mystery Box System** - Three box types (Rare, Epic, Legendary) with configurable probabilities
- **Rarity-Based NFTs** - Four rarity levels (Common, Rare, Epic, Legendary)
- **Secure & Fair** - Provably fair randomness with ReentrancyGuard protection
- **Fully Configurable** - Owner can update prices, probabilities, and values
- **Statistics Tracking** - Track total boxes opened and value distributed
- **Comprehensive Tests** - 50/50 tests passing (unit, fuzz, integration)

## Contracts

### LPRewardNFT
ERC721 NFT contract for LP reward tokens with rarity system and metadata storage.

### MysteryBox
Mystery box contract that handles box sales, randomness generation, and NFT distribution.

## Quick Start

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Base Sepolia ETH ([Get from faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet))

### Installation

```bash
# Install dependencies
forge install

# Build contracts
forge build

# Run tests
forge test
```

### Deploy to Base Sepolia

```bash
# Configure environment
cp .env.example .env
# Edit .env with your PRIVATE_KEY and BASESCAN_API_KEY

# Deploy and verify
forge script script/Deploy.s.sol \
  --rpc-url base_sepolia \
  --broadcast \
  --verify \
  -vvvv
```

See [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md) for detailed instructions.

## Test Results

```
Ran 3 test suites: 50 tests passed, 0 failed

LPRewardNFT: 21/21 tests passing
MysteryBox: 27/27 tests passing
Counter: 2/2 tests passing
```

Run tests:
```bash
forge test              # Run all tests
forge test -vvv         # Verbose output
forge test --gas-report # With gas reporting
```

## Documentation

- **[CONTRACT_README.md](./CONTRACT_README.md)** - Detailed contract documentation
- **[DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md)** - Step-by-step deployment guide
- **[FRONTEND_INTEGRATION.md](./FRONTEND_INTEGRATION.md)** - Frontend integration guide

## Contract Interactions

### Open a Mystery Box

```bash
cast send <MYSTERY_BOX_ADDRESS> \
  "openBox(uint8)" 0 \
  --value 3.2ether \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

### Get Your NFTs

```bash
cast call <LP_REWARD_NFT_ADDRESS> \
  "tokensOfOwner(address)(uint256[])" <YOUR_ADDRESS> \
  --rpc-url base_sepolia
```

See [CONTRACT_README.md](./CONTRACT_README.md) for more examples.

## Development

```bash
forge build              # Build contracts
forge test               # Run tests
forge fmt                # Format code
forge coverage           # Generate coverage
./export-abis.sh         # Export ABIs for frontend
```

## Project Structure

```
cryptobox-sc/
src/
LPRewardNFT.sol      # ERC721 NFT contract
MysteryBox.sol       # Mystery box contract
test/
LPRewardNFT.t.sol    # NFT contract tests
MysteryBox.t.sol     # Mystery box tests
script/
Deploy.s.sol         # Deployment script
foundry.toml             # Foundry configuration
README.md                # This file
```

## Security

⚠️ **Important**: Current randomness implementation is NOT production-ready. For mainnet deployment:

1. Integrate [Chainlink VRF](https://docs.chain.link/vrf) for verifiable randomness
2. Conduct professional security audit
3. Test thoroughly on testnet
4. Set up multisig for owner operations

See [CONTRACT_README.md](./CONTRACT_README.md#security-considerations) for details.

## Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Write tests for new features
4. Ensure all tests pass: `forge test`
5. Submit a pull request

## License

MIT License - see [LICENSE](./LICENSE) file for details.

## Links

- **Frontend**: [../cryptobox-fe](../cryptobox-fe)
- **Base Sepolia Explorer**: https://sepolia.basescan.org/
- **Foundry Book**: https://book.getfoundry.sh/

## Support

- **Documentation**: [CONTRACT_README.md](./CONTRACT_README.md)
- **Deployment Guide**: [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md)
- **Frontend Integration**: [FRONTEND_INTEGRATION.md](./FRONTEND_INTEGRATION.md)
- **Open an Issue**: https://github.com/yourusername/cryptobox-sc/issues

---

**Built with ❤️ using Foundry and OpenZeppelin**
