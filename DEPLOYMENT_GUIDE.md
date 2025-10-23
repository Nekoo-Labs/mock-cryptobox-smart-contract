# 🚀 Deployment Guide

Step-by-step guide to deploy CryptoBox smart contracts to Base Sepolia testnet.

## 📋 Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Wallet with Base Sepolia ETH ([Get from faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet))
- BaseScan API key ([Get from BaseScan](https://basescan.org/myapikey))

## 🔧 Setup

### 1. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your values
nano .env
```

Required variables:
```env
PRIVATE_KEY=your_private_key_here
BASE_SEPOLIA_RPC_URL=https://sepolia.base.org
BASESCAN_API_KEY=your_basescan_api_key
```

### 2. Verify Setup

```bash
# Check Foundry installation
forge --version

# Build contracts
forge build

# Run tests
forge test
```

## 📦 Deployment Steps

### Step 1: Deploy to Base Sepolia

```bash
forge script script/Deploy.s.sol \
  --rpc-url base_sepolia \
  --broadcast \
  --verify \
  -vvvv
```

**What happens:**
1. Deploys `LPRewardNFT` contract
2. Deploys `MysteryBox` contract
3. Authorizes MysteryBox to mint NFTs
4. Verifies contracts on BaseScan

### Step 2: Save Contract Addresses

The deployment will output addresses like:

```
=== Deployment Summary ===
LPRewardNFT: 0x1234...
MysteryBox: 0x5678...
```

**Save these addresses!** You'll need them for:
- Frontend integration
- Contract verification
- Future interactions

### Step 3: Verify Deployment

Check contracts on BaseScan Sepolia:
- LPRewardNFT: `https://sepolia.basescan.org/address/0x1234...`
- MysteryBox: `https://sepolia.basescan.org/address/0x5678...`

Verify:
- ✅ Contracts are verified (green checkmark)
- ✅ MysteryBox is authorized minter
- ✅ Box configurations are correct

## 🧪 Post-Deployment Testing

### Test Box Opening

```bash
# Open a Rare Box (BoxType = 0)
cast send <MYSTERY_BOX_ADDRESS> \
  "openBox(uint8)" 0 \
  --value 3.2ether \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

### Check Your NFT

```bash
# Get your token IDs
cast call <LP_REWARD_NFT_ADDRESS> \
  "tokensOfOwner(address)(uint256[])" <YOUR_ADDRESS> \
  --rpc-url base_sepolia

# Get NFT metadata (replace TOKEN_ID)
cast call <LP_REWARD_NFT_ADDRESS> \
  "getMetadata(uint256)((uint8,uint256,uint256))" <TOKEN_ID> \
  --rpc-url base_sepolia
```

### Check Box Stats

```bash
cast call <MYSTERY_BOX_ADDRESS> \
  "getStats()(uint256,uint256,uint256)" \
  --rpc-url base_sepolia
```

## 🔄 Frontend Integration

### Export ABIs

```bash
./export-abis.sh
```

This copies ABIs to `../cryptobox-fe/src/abi/`

### Update Frontend Addresses

Edit `cryptobox-fe/src/lib/addresses.ts`:

```typescript
export const CONTRACTS = {
  baseSepolia: {
    lpRewardNFT: "0x1234...", // Your deployed address
    mysteryBox: "0x5678...",  // Your deployed address
  },
} as const;
```

## 🎛️ Contract Configuration

### Update Box Prices

```bash
cast send <MYSTERY_BOX_ADDRESS> \
  "updateBoxConfig(uint8,uint256,bool)" \
  0 \
  5000000000000000000 \
  true \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

### Update Rarity Probabilities

```bash
# Update Rare Box probabilities (must sum to 10000)
cast send <MYSTERY_BOX_ADDRESS> \
  "updateRarityProbabilities(uint8,uint256,uint256,uint256,uint256)" \
  0 \
  5000 \
  3000 \
  1500 \
  500 \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

### Update NFT Values

```bash
# Update Common NFT value to 2 ETH
cast send <MYSTERY_BOX_ADDRESS> \
  "updateNFTValue(uint8,uint256)" \
  0 \
  2000000000000000000 \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

### Update Base URI

```bash
cast send <MYSTERY_BOX_ADDRESS> \
  "updateBaseURI(string)" \
  "https://api.cryptobox.io/metadata/" \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

## 💰 Withdraw Funds

```bash
cast send <MYSTERY_BOX_ADDRESS> \
  "withdraw(address)" \
  <RECIPIENT_ADDRESS> \
  --rpc-url base_sepolia \
  --private-key $PRIVATE_KEY
```

## 🔐 Security Checklist

Before mainnet deployment:

- [ ] Contracts audited by professional auditor
- [ ] All tests passing (50/50)
- [ ] Fuzz tests run with 10,000+ iterations
- [ ] Integrate Chainlink VRF for production randomness
- [ ] Set up multisig for owner operations
- [ ] Configure proper access controls
- [ ] Set up monitoring and alerts
- [ ] Prepare emergency pause mechanism
- [ ] Document all admin functions
- [ ] Test on testnet for at least 1 week

## 🚨 Troubleshooting

### Deployment Fails

**Error: "Insufficient funds"**
- Get more Base Sepolia ETH from faucet
- Check balance: `cast balance <YOUR_ADDRESS> --rpc-url base_sepolia`

**Error: "Nonce too low"**
- Reset nonce or wait for pending transactions

**Error: "Contract verification failed"**
- Check BaseScan API key
- Retry verification manually on BaseScan

### Contract Interaction Fails

**Error: "Execution reverted"**
- Check function parameters
- Verify you're the owner for admin functions
- Ensure sufficient ETH for value transfers

**Error: "Transaction underpriced"**
- Increase gas price
- Wait for network congestion to clear

## 📊 Monitoring

### Track Contract Activity

```bash
# Watch for BoxOpened events
cast logs \
  --address <MYSTERY_BOX_ADDRESS> \
  --from-block latest \
  --rpc-url base_sepolia

# Get total boxes opened
cast call <MYSTERY_BOX_ADDRESS> \
  "totalBoxesOpened()(uint256)" \
  --rpc-url base_sepolia
```

### Check Contract Balance

```bash
cast balance <MYSTERY_BOX_ADDRESS> --rpc-url base_sepolia
```

## 🎯 Next Steps

1. ✅ Deploy contracts
2. ✅ Verify on BaseScan
3. ✅ Test box opening
4. ✅ Export ABIs to frontend
5. ✅ Update frontend addresses
6. ✅ Test frontend integration
7. ✅ Upload NFT metadata to IPFS
8. ✅ Update base URI
9. ✅ Announce launch
10. ✅ Monitor contract activity

## 📚 Resources

- [Foundry Book](https://book.getfoundry.sh/)
- [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet)
- [BaseScan Sepolia](https://sepolia.basescan.org/)
- [Base Network Docs](https://docs.base.org/)
- [Frontend Integration Guide](./FRONTEND_INTEGRATION.md)
- [Contract README](./CONTRACT_README.md)

## 🆘 Need Help?

1. Check [Troubleshooting](#troubleshooting) section
2. Review [Contract README](./CONTRACT_README.md)
3. Check Foundry documentation
4. Open an issue on GitHub

---

**Ready to deploy to mainnet?** Review the [Security Checklist](#security-checklist) first!
