#!/bin/bash

# Export ABIs for Frontend Integration
# This script extracts contract ABIs and exports them to the frontend directory

echo "🔧 Exporting Contract ABIs..."

# Build contracts first
echo "Building contracts..."
forge build

# Create ABI directory in frontend
FRONTEND_ABI_DIR="../cryptobox-fe/src/abi"
mkdir -p "$FRONTEND_ABI_DIR"

# Export LPRewardNFT ABI
echo "Exporting LPRewardNFT ABI..."
cat out/LPRewardNFT.sol/LPRewardNFT.json | jq '.abi' > "$FRONTEND_ABI_DIR/LPRewardNFT.json"

# Export MysteryBox ABI
echo "Exporting MysteryBox ABI..."
cat out/MysteryBox.sol/MysteryBox.json | jq '.abi' > "$FRONTEND_ABI_DIR/MysteryBox.json"

echo "✅ ABIs exported successfully to $FRONTEND_ABI_DIR"
echo ""
echo "📝 Next steps:"
echo "1. Deploy contracts to Base Sepolia"
echo "2. Update contract addresses in frontend"
echo "3. Test integration with frontend"
