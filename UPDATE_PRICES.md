# Update Mystery Box Prices

This guide explains how to update the mystery box prices on the deployed contract.

## Current Situation

**Contract Address**: `0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9` (Base Sepolia)

**Current Prices** (too high for testnet):
- Rare Box: 3.2 ETH
- Epic Box: 3.2 ETH  
- Legendary Box: 3.2 ETH

**New Prices** (testnet-friendly):
- Rare Box: 0.001 ETH
- Epic Box: 0.002 ETH
- Legendary Box: 0.005 ETH

## Prerequisites

1. You must be the contract owner
2. Your wallet must have some ETH for gas fees on Base Sepolia
3. Your private key must be in `.env` file

## Steps to Update Prices

### 1. Verify Your Environment

Make sure your `.env` file has:
```bash
PRIVATE_KEY=your_private_key_here
BASE_SEPOLIA_RPC_URL=https://sepolia.base.org
```

### 2. Run the Update Script

```bash
cd /home/sltr91025/code-repository/hackathon/cryptobox/cryptobox-sc

# Dry run (simulation)
forge script script/UpdatePrices.s.sol:UpdatePricesScript \
  --rpc-url $BASE_SEPOLIA_RPC_URL

# Actual execution (broadcasts transactions)
forge script script/UpdatePrices.s.sol:UpdatePricesScript \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --broadcast \
  --verify
```

### 3. Verify the Update

After the transaction is confirmed, verify the new prices:

```bash
# Check Rare Box price
cast call 0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9 \
  "getBoxConfig(uint8)(uint256,bool,uint256)" 0 \
  --rpc-url $BASE_SEPOLIA_RPC_URL

# Check Epic Box price
cast call 0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9 \
  "getBoxConfig(uint8)(uint256,bool,uint256)" 1 \
  --rpc-url $BASE_SEPOLIA_RPC_URL

# Check Legendary Box price
cast call 0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9 \
  "getBoxConfig(uint8)(uint256,bool,uint256)" 2 \
  --rpc-url $BASE_SEPOLIA_RPC_URL
```

Expected output for each:
- Rare: `1000000000000000` (0.001 ETH in wei)
- Epic: `2000000000000000` (0.002 ETH in wei)
- Legendary: `5000000000000000` (0.005 ETH in wei)

## Frontend Update

**Good news**: The frontend is already configured to fetch prices from the contract!

The frontend uses `useBoxConfig` hook which calls `getBoxConfig()` on-chain, so it will automatically display the new prices once the contract is updated.

### What Changed in Frontend

1. **`src/hooks/useOpenBox.ts`**: Now accepts price as parameter (uses actual on-chain price)
2. **`src/components/mystery-boxes-grid-integrated.tsx`**: Fetches price from contract and passes it to transaction
3. **`src/lib/contracts.ts`**: Updated fallback prices (used only if contract fetch fails)

### Test the Frontend

After updating contract prices:

1. Refresh your frontend application
2. The prices should automatically update to 0.001/0.002/0.005 ETH
3. Try opening a box - transaction should succeed with correct payment

## Troubleshooting

### "You are not the contract owner"
- Make sure the private key in `.env` matches the deployer address
- Check contract owner: `cast call 0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9 "owner()(address)" --rpc-url $BASE_SEPOLIA_RPC_URL`

### Transaction Fails
- Ensure you have enough ETH for gas on Base Sepolia
- Get testnet ETH from: https://www.coinbase.com/faucets/base-ethereum-sepolia-faucet

### Frontend Still Shows Old Prices
- Hard refresh the page (Ctrl+Shift+R or Cmd+Shift+R)
- Clear browser cache
- Check browser console for errors
- Verify contract was actually updated using `cast call` commands above

## Manual Update (Alternative Method)

If you prefer to update manually via Etherscan:

1. Go to: https://sepolia.basescan.org/address/0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9#writeContract
2. Connect your wallet (must be owner)
3. Call `updateBoxConfig` for each box type:
   - Box Type 0 (Rare): price = `1000000000000000`, isActive = `true`
   - Box Type 1 (Epic): price = `2000000000000000`, isActive = `true`
   - Box Type 2 (Legendary): price = `5000000000000000`, isActive = `true`

## Summary

✅ Created `UpdatePrices.s.sol` script  
✅ Updated frontend to use on-chain prices  
✅ Frontend will auto-update after contract change  
✅ No frontend redeployment needed  

Just run the script and the entire system will use the new prices!
