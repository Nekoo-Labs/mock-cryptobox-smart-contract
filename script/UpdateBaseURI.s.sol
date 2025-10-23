// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MysteryBox} from "src/MysteryBox.sol";

/// @title Update Base URI Script
/// @notice Script to update the base URI for NFT metadata
contract UpdateBaseURIScript is Script {
    // Contract address on Base Sepolia
    address constant MYSTERY_BOX = 0xe164de6c927398bd7490647f7cefE12e5b3ce68a;
    
    // New base URI pointing to your Next.js API on Vercel
    string constant NEW_BASE_URI = "https://cryptobox-fe.vercel.app/api/metadata/";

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
        
        console.log("\n=== Current Base URI ===");
        console.log(mysteryBox.baseURI());
        
        console.log("\n=== Updating Base URI ===");
        console.log("New Base URI:", NEW_BASE_URI);
        
        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);
        
        // Update base URI
        mysteryBox.updateBaseURI(NEW_BASE_URI);
        console.log("Base URI updated successfully!");
        
        vm.stopBroadcast();
        
        console.log("\n=== Updated Base URI ===");
        console.log(mysteryBox.baseURI());
        
        console.log("\n=== Example Token URIs ===");
        console.log("Common:", string(abi.encodePacked(NEW_BASE_URI, "common.json")));
        console.log("Rare:", string(abi.encodePacked(NEW_BASE_URI, "rare.json")));
        console.log("Epic:", string(abi.encodePacked(NEW_BASE_URI, "epic.json")));
        console.log("Legendary:", string(abi.encodePacked(NEW_BASE_URI, "legendary.json")));
        
        console.log("\n=== Next Steps ===");
        console.log("1. Deploy your Next.js app to Vercel");
        console.log("2. Update NEW_BASE_URI in this script with your production domain");
        console.log("3. Run this script again to update to production URL");
        console.log("4. Test metadata URLs in browser");
    }
}
