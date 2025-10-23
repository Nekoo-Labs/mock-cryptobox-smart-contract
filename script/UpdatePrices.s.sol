// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MysteryBox} from "src/MysteryBox.sol";

/// @title Update Prices Script
/// @notice Script to update mystery box prices on deployed contract
contract UpdatePricesScript is Script {
    // Contract address on Base Sepolia
    address constant MYSTERY_BOX = 0xe164de6c927398bd7490647f7cefE12e5b3ce68a;
    
    // New testnet-friendly prices
    uint256 constant RARE_PRICE = 0.001 ether;
    uint256 constant EPIC_PRICE = 0.002 ether;
    uint256 constant LEGENDARY_PRICE = 0.005 ether;

    function run() public {
        // Load deployer private key
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("=== Update Mystery Box Prices ===");
        console.log("Deployer:", deployer);
        console.log("MysteryBox Contract:", MYSTERY_BOX);
        console.log("Chain ID:", block.chainid);
        console.log("");

        // Get contract instance
        MysteryBox mysteryBox = MysteryBox(payable(MYSTERY_BOX));

        // Verify ownership
        address owner = mysteryBox.owner();
        console.log("Contract Owner:", owner);
        require(owner == deployer, "You are not the contract owner!");
        console.log("");

        // Display current prices
        console.log("=== Current Prices ===");
        MysteryBox.BoxConfig memory rareBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        console.log("Rare Box:", rareBox.price);
        
        MysteryBox.BoxConfig memory epicBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Epic);
        console.log("Epic Box:", epicBox.price);
        
        MysteryBox.BoxConfig memory legendaryBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Legendary);
        console.log("Legendary Box:", legendaryBox.price);
        console.log("");

        vm.startBroadcast(deployerPrivateKey);

        // Update Rare Box price
        console.log("Updating Rare Box price to:", RARE_PRICE);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Rare, RARE_PRICE, true);

        // Update Epic Box price
        console.log("Updating Epic Box price to:", EPIC_PRICE);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Epic, EPIC_PRICE, true);

        // Update Legendary Box price
        console.log("Updating Legendary Box price to:", LEGENDARY_PRICE);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Legendary, LEGENDARY_PRICE, true);

        vm.stopBroadcast();

        console.log("");
        console.log("=== Updated Prices ===");
        
        rareBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        console.log("Rare Box:", rareBox.price, "wei (0.001 ETH)");
        
        epicBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Epic);
        console.log("Epic Box:", epicBox.price, "wei (0.002 ETH)");
        
        legendaryBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Legendary);
        console.log("Legendary Box:", legendaryBox.price, "wei (0.005 ETH)");
        
        console.log("");
        console.log("Price update complete!");
        console.log("Frontend will automatically fetch new prices from contract.");
    }
}
