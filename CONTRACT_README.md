# 🎁 CryptoBox Smart Contracts

Smart contracts for the CryptoBox mystery box dApp - a decentralized platform for LP NFT distribution through provably fair mystery boxes.

## 📋 Overview

The CryptoBox smart contract system consists of two main contracts:

1. **LPRewardNFT** - ERC721 NFT contract for LP reward tokens with rarity system
2. **MysteryBox** - Mystery box contract that handles box sales and NFT distribution

## 🏗️ Architecture

### LPRewardNFT Contract

An ERC721 NFT contract with the following features:

- **Rarity System**: 4 rarity levels (Common, Rare, Epic, Legendary)
- **Metadata Storage**: On-chain metadata including rarity, value, and mint timestamp
- **Authorized Minters**: Only authorized addresses (like MysteryBox contract) can mint
- **Batch Minting**: Support for minting multiple NFTs in a single transaction
- **Owner Queries**: Get all token IDs owned by an address

### MysteryBox Contract

A mystery box contract with the following features:

- **Multiple Box Types**: Rare, Epic, and Legendary boxes with different rarity distributions
- **Provably Fair**: Pseudo-random NFT distribution based on block data
- **Configurable**: Owner can update box prices, probabilities, and NFT values
- **Statistics Tracking**: Tracks total boxes opened and value distributed
- **Refund Mechanism**: Automatically refunds excess payment

## 📊 Rarity Probabilities

### Rare Box (3.2 ETH)
- Common: 60%
- Rare: 30%
- Epic: 8%
- Legendary: 2%

### Epic Box (3.2 ETH)
- Common: 40%
- Rare: 35%
- Epic: 20%
- Legendary: 5%

### Legendary Box (3.2 ETH)
- Common: 20%
- Rare: 30%
- Epic: 35%
- Legendary: 15%

## 💎 NFT Values

- **Common**: 1 ETH
- **Rare**: 3.2 ETH
- **Epic**: 5 ETH
- **Legendary**: 10 ETH

## 🚀 Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Node.js 20+ (for frontend integration)
- A wallet with testnet ETH (Base Sepolia)

### Installation

1. **Clone the repository**
   ```bash
   cd cryptobox-sc
   ```

2. **Install dependencies**
   ```bash
   forge install
   ```

3. **Set up environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your private key and RPC URLs
   ```

## 🧪 Testing

### Run all tests
```bash
forge test
```

### Run tests with gas reporting
```bash
forge test --gas-report
```

### Run tests with detailed output
```bash
forge test -vvv
```

### Run specific test file
```bash
forge test --match-path test/MysteryBox.t.sol
```

### Run specific test function
```bash
forge test --match-test test_OpenBox_RareBox
```

### Run fuzz tests with custom iterations
```bash
forge test --fuzz-runs 10000
```

### Generate coverage report
```bash
forge coverage
```

## 📦 Deployment

### Deploy to Base Sepolia Testnet

1. **Ensure you have testnet ETH**
   - Get Base Sepolia ETH from [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet)

2. **Run deployment script**
   ```bash
   forge script script/Deploy.s.sol \
     --rpc-url base_sepolia \
     --broadcast \
     --verify \
     -vvvv
   ```

3. **Save contract addresses**
   - The deployment script will output contract addresses
   - Save these for frontend integration

### Deploy to Base Mainnet

⚠️ **WARNING**: Deploying to mainnet involves real funds. Ensure you:
- Have thoroughly tested on testnet
- Have audited the contracts
- Understand the risks

```bash
forge script script/Deploy.s.sol \
  --rpc-url base \
  --broadcast \
  --verify \
  -vvvv
```

## 🔧 Contract Interaction

### Using Cast (Foundry CLI)

#### Open a mystery box
```bash
cast send <MYSTERY_BOX_ADDRESS> \
  "openBox(uint8)" 0 \
  --value 3.2ether \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

#### Check box configuration
```bash
cast call <MYSTERY_BOX_ADDRESS> \
  "getBoxConfig(uint8)(uint256,bool,uint256)" 0 \
  --rpc-url base_sepolia
```

#### Get user's NFTs
```bash
cast call <LP_REWARD_NFT_ADDRESS> \
  "tokensOfOwner(address)(uint256[])" <USER_ADDRESS> \
  --rpc-url base_sepolia
```

#### Get NFT metadata
```bash
cast call <LP_REWARD_NFT_ADDRESS> \
  "getMetadata(uint256)((uint8,uint256,uint256))" <TOKEN_ID> \
  --rpc-url base_sepolia
```

## 🔐 Security Considerations

### Current Implementation

The current randomness implementation uses:
- `block.timestamp`
- `block.prevrandao`
- `msg.sender`
- `blockhash(block.number - 1)`
- Internal nonce

⚠️ **This is NOT cryptographically secure for production use.**

### Production Recommendations

For production deployment, integrate **Chainlink VRF (Verifiable Random Function)**:

1. Install Chainlink contracts:
   ```bash
   forge install smartcontractkit/chainlink-brownie-contracts
   ```

2. Implement VRF consumer in MysteryBox contract
3. Request randomness from Chainlink VRF
4. Use callback to mint NFT with verifiable randomness

See [Chainlink VRF Documentation](https://docs.chain.link/vrf/v2/introduction) for implementation details.

### Other Security Measures

- ✅ ReentrancyGuard on `openBox` function
- ✅ Access control with Ownable
- ✅ Input validation on all functions
- ✅ Custom errors for gas efficiency
- ✅ CEI (Checks-Effects-Interactions) pattern

## 📝 Contract ABIs

After building, ABIs are located in:
```
out/LPRewardNFT.sol/LPRewardNFT.json
out/MysteryBox.sol/MysteryBox.json
```

### Export ABIs for Frontend

```bash
# Create ABI directory
mkdir -p ../cryptobox-fe/src/abi

# Copy ABIs
cat out/LPRewardNFT.sol/LPRewardNFT.json | jq '.abi' > ../cryptobox-fe/src/abi/LPRewardNFT.json
cat out/MysteryBox.sol/MysteryBox.json | jq '.abi' > ../cryptobox-fe/src/abi/MysteryBox.json
```

## 🔄 Frontend Integration

### Contract Addresses File

Create `src/lib/addresses.ts` in frontend:

```typescript
export const CONTRACTS = {
  baseSepolia: {
    lpRewardNFT: "0x...", // From deployment
    mysteryBox: "0x...",  // From deployment
  },
  base: {
    lpRewardNFT: "0x...",
    mysteryBox: "0x...",
  },
} as const;
```

### Example Wagmi Hook

```typescript
import { useWriteContract, useWaitForTransactionReceipt } from 'wagmi';
import MysteryBoxABI from '@/abi/MysteryBox.json';
import { CONTRACTS } from '@/lib/addresses';

export function useOpenBox() {
  const { writeContract, data: hash } = useWriteContract();
  
  const openBox = (boxType: number) => {
    writeContract({
      address: CONTRACTS.baseSepolia.mysteryBox,
      abi: MysteryBoxABI,
      functionName: 'openBox',
      args: [boxType],
      value: parseEther('3.2'),
    });
  };

  const { isLoading, isSuccess } = useWaitForTransactionReceipt({ hash });

  return { openBox, isLoading, isSuccess };
}
```

## 📊 Gas Optimization

The contracts are optimized for gas efficiency:

- Custom errors instead of require strings
- Efficient storage packing
- Minimal external calls
- Batch operations support

### Gas Reports

Run gas reports to see function costs:
```bash
forge test --gas-report
```

## 🧰 Useful Commands

### Build
```bash
forge build
```

### Clean
```bash
forge clean
```

### Format code
```bash
forge fmt
```

### Update dependencies
```bash
forge update
```

### Generate documentation
```bash
forge doc
```

### Flatten contracts (for verification)
```bash
forge flatten src/MysteryBox.sol
```

## 📚 Additional Resources

- [Foundry Book](https://book.getfoundry.sh/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Base Network Docs](https://docs.base.org/)
- [Chainlink VRF](https://docs.chain.link/vrf)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new features
4. Ensure all tests pass: `forge test`
5. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details

## ⚠️ Disclaimer

This code is provided as-is for educational and development purposes. It has not been audited. Use at your own risk. Always conduct thorough testing and professional audits before deploying to mainnet with real funds.

## 🔗 Links

- **Frontend Repository**: [cryptobox-fe](../cryptobox-fe)
- **Base Sepolia Explorer**: https://sepolia.basescan.org/
- **Base Mainnet Explorer**: https://basescan.org/

## 📞 Support

For issues and questions:
1. Check existing GitHub issues
2. Review the documentation
3. Open a new issue with detailed information

---

**Built with ❤️ using Foundry and OpenZeppelin**
