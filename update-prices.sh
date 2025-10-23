#!/bin/bash

# Update Mystery Box Prices Script
# This script updates the box prices on the deployed contract

set -e

echo "================================"
echo "Update Mystery Box Prices"
echo "================================"
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found!"
    echo "Please create .env file with your PRIVATE_KEY and BASE_SEPOLIA_RPC_URL"
    exit 1
fi

# Source environment variables
source .env

# Check if PRIVATE_KEY is set
if [ -z "$PRIVATE_KEY" ]; then
    echo "❌ Error: PRIVATE_KEY not set in .env"
    exit 1
fi

# Check if RPC URL is set
if [ -z "$BASE_SEPOLIA_RPC_URL" ]; then
    echo "⚠️  Warning: BASE_SEPOLIA_RPC_URL not set, using default"
    BASE_SEPOLIA_RPC_URL="https://sepolia.base.org"
fi

echo "Contract: 0x58Fb0D3357563Ee7422042AC23c0F63D8724E1D9"
echo "Network: Base Sepolia"
echo "RPC: $BASE_SEPOLIA_RPC_URL"
echo ""

# Ask for confirmation
read -p "Do you want to proceed with price update? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo "Running simulation first..."
echo ""

# Dry run
forge script script/UpdatePrices.s.sol:UpdatePricesScript \
  --rpc-url $BASE_SEPOLIA_RPC_URL

echo ""
echo "Simulation successful! ✅"
echo ""
read -p "Proceed with actual transaction? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo "Broadcasting transaction..."
echo ""

# Actual execution
forge script script/UpdatePrices.s.sol:UpdatePricesScript \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --broadcast

echo ""
echo "================================"
echo "✅ Price update complete!"
echo "================================"
echo ""
echo "New prices:"
echo "  - Rare Box: 0.001 ETH"
echo "  - Epic Box: 0.002 ETH"
echo "  - Legendary Box: 0.005 ETH"
echo ""
echo "Frontend will automatically fetch new prices."
echo "No frontend redeployment needed!"
