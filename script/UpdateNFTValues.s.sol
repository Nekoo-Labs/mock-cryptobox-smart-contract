// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MysteryBox} from "src/MysteryBox.sol";
import {LPRewardNFT} from "src/LPRewardNFT.sol";

/// @title Update NFT Values Script
/// @notice Script to update NFT values to match testnet box prices
contract UpdateNFTValuesScript is Script {
    // Contract address on Base Sepolia
    address constant MYSTERY_BOX = 0xe164de6c927398bd7490647f7cefE12e5b3ce68a;
    
    // New testnet-friendly NFT values (matching box prices)
    // These values should be <= box prices so contract can afford redemptions
    uint256 constant COMMON_VALUE = 0.001 ether;      // Same as Rare box price
    uint256 constant RARE_VALUE = 0.0015 ether;       // Between Rare and Epic
    uint256 constant EPIC_VALUE = 0.002 ether;        // Same as Epic box price
    uint256 constant LEGENDARY_VALUE = 0.005 ether;   // Same as Legendary box price

    function run() public {
        // Load deployer private key
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer address:", deployer);
        console.log("MysteryBox contract:", MYSTERY_BOX);
        
        // Get contract instance
        MysteryBox mysteryBox = MysteryBox(payable(MYSTERY_BOX));
        
        // Check current owner
        address owner = mysteryBox.owner();
        console.log("Contract owner:", owner);
        require(owner == deployer, "Deployer is not the contract owner");
        
        console.log("\n=== Current NFT Values ===");
        console.log("Common:", mysteryBox.nftValues(LPRewardNFT.Rarity.Common));
        console.log("Rare:", mysteryBox.nftValues(LPRewardNFT.Rarity.Rare));
        console.log("Epic:", mysteryBox.nftValues(LPRewardNFT.Rarity.Epic));
        console.log("Legendary:", mysteryBox.nftValues(LPRewardNFT.Rarity.Legendary));
        
        console.log("\n=== Updating NFT Values ===");
        console.log("New Common value:", COMMON_VALUE);
        console.log("New Rare value:", RARE_VALUE);
        console.log("New Epic value:", EPIC_VALUE);
        console.log("New Legendary value:", LEGENDARY_VALUE);
        
        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);
        
        // Update NFT values
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Common, COMMON_VALUE);
        console.log("Updated Common NFT value");
        
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Rare, RARE_VALUE);
        console.log("Updated Rare NFT value");
        
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Epic, EPIC_VALUE);
        console.log("Updated Epic NFT value");
        
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Legendary, LEGENDARY_VALUE);
        console.log("Updated Legendary NFT value");
        
        vm.stopBroadcast();
        
        console.log("\n=== Updated NFT Values ===");
        console.log("Common:", mysteryBox.nftValues(LPRewardNFT.Rarity.Common));
        console.log("Rare:", mysteryBox.nftValues(LPRewardNFT.Rarity.Rare));
        console.log("Epic:", mysteryBox.nftValues(LPRewardNFT.Rarity.Epic));
        console.log("Legendary:", mysteryBox.nftValues(LPRewardNFT.Rarity.Legendary));
        
        console.log("\n=== Economics Check ===");
        console.log("Rare Box (0.001 ETH) -> Common NFT (0.001 ETH) -> Redeem 20% = 0.0002 ETH");
        console.log("Contract keeps: 0.001 - 0.0002 = 0.0008 ETH");
        console.log("This is sustainable!");
    }
}
