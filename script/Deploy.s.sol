// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {LPRewardNFT} from "src/LPRewardNFT.sol";
import {MysteryBox} from "src/MysteryBox.sol";

/// @title Deploy Script
/// @notice Deployment script for CryptoBox contracts
contract DeployScript is Script {
    // Default base URI for NFT metadata
    string constant DEFAULT_BASE_URI = "https://api.cryptobox.io/metadata/";

    function run() public {
        // Load deployment parameters
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("=== CryptoBox Deployment ===");
        console.log("Deployer:", deployer);
        console.log("Chain ID:", block.chainid);
        console.log("");

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy LP Reward NFT contract
        console.log("Deploying LPRewardNFT...");
        LPRewardNFT lpRewardNFT = new LPRewardNFT(deployer);
        console.log("LPRewardNFT deployed at:", address(lpRewardNFT));
        console.log("");

        // 2. Deploy MysteryBox contract
        console.log("Deploying MysteryBox...");
        MysteryBox mysteryBox = new MysteryBox(
            deployer,
            address(lpRewardNFT),
            DEFAULT_BASE_URI
        );
        console.log("MysteryBox deployed at:", address(mysteryBox));
        console.log("");

        // 3. Authorize MysteryBox contract to mint NFTs
        console.log("Authorizing MysteryBox as minter...");
        lpRewardNFT.authorizeMinter(address(mysteryBox));
        console.log("MysteryBox authorized");
        console.log("");

        vm.stopBroadcast();

        // Verify deployment
        console.log("=== Deployment Verification ===");
        require(lpRewardNFT.owner() == deployer, "LPRewardNFT owner incorrect");
        require(mysteryBox.owner() == deployer, "MysteryBox owner incorrect");
        require(
            lpRewardNFT.authorizedMinters(address(mysteryBox)),
            "MysteryBox not authorized"
        );
        console.log("All checks passed!");
        console.log("");

        // Display deployment summary
        console.log("=== Deployment Summary ===");
        console.log("LPRewardNFT:", address(lpRewardNFT));
        console.log("MysteryBox:", address(mysteryBox));
        console.log("");
        console.log("=== Box Configurations ===");
        
        MysteryBox.BoxConfig memory rareBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        console.log("Rare Box - Price:", rareBox.price, "Active:", rareBox.isActive);
        
        MysteryBox.BoxConfig memory epicBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Epic);
        console.log("Epic Box - Price:", epicBox.price, "Active:", epicBox.isActive);
        
        MysteryBox.BoxConfig memory legendaryBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Legendary);
        console.log("Legendary Box - Price:", legendaryBox.price, "Active:", legendaryBox.isActive);
        console.log("");

        console.log("=== Next Steps ===");
        console.log("1. Verify contracts on block explorer");
        console.log("2. Update frontend with contract addresses");
        console.log("3. Upload NFT metadata to IPFS/server");
        console.log("4. Update base URI if needed");
    }
}
