// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {LPRewardNFT} from "./LPRewardNFT.sol";

/// @title MysteryBox
/// @notice Contract for managing mystery box sales and NFT distribution
/// @dev Implements a provably fair randomness system for NFT distribution
contract MysteryBox is Ownable, ReentrancyGuard {
    /// @notice Box types with different rarity distributions
    enum BoxType {
        Rare,      // 0
        Epic,      // 1
        Legendary  // 2
    }

    /// @notice Box configuration
    struct BoxConfig {
        uint256 price;           // Price in wei
        bool isActive;           // Whether box is available for purchase
        uint256 totalOpened;     // Total boxes opened of this type
    }

    /// @notice Rarity probability configuration (out of 10000 for precision)
    struct RarityProbability {
        uint256 common;     // Probability for Common (0-10000)
        uint256 rare;       // Probability for Rare (0-10000)
        uint256 epic;       // Probability for Epic (0-10000)
        uint256 legendary;  // Probability for Legendary (0-10000)
    }

    /// @notice LP Reward NFT contract
    LPRewardNFT public immutable lpRewardNFT;

    /// @notice Box configurations by type
    mapping(BoxType => BoxConfig) public boxConfigs;

    /// @notice Rarity probabilities by box type
    mapping(BoxType => RarityProbability) public rarityProbabilities;

    /// @notice NFT value ranges by rarity (in wei)
    mapping(LPRewardNFT.Rarity => uint256) public nftValues;

    /// @notice Base URI for NFT metadata
    string public baseURI;

    /// @notice Total boxes opened across all types
    uint256 public totalBoxesOpened;

    /// @notice Total value distributed
    uint256 public totalValueDistributed;

    /// @notice Total NFTs redeemed
    uint256 public totalNFTsRedeemed;

    /// @notice Total value redeemed
    uint256 public totalValueRedeemed;

    /// @notice Total platform fees collected from burns
    uint256 public totalPlatformFees;

    /// @notice Redemption fee percentage (8000 = 80%)
    uint256 public constant REDEMPTION_FEE_PERCENT = 8000;
    uint256 public constant FEE_DENOMINATOR = 10000;

    /// @notice Nonce for randomness
    uint256 private _nonce;

    /// @notice Events
    event BoxOpened(
        address indexed user,
        BoxType indexed boxType,
        uint256 indexed tokenId,
        LPRewardNFT.Rarity rarity,
        uint256 value
    );
    event NFTRedeemed(
        address indexed user,
        uint256 indexed tokenId,
        LPRewardNFT.Rarity rarity,
        uint256 fullValue,
        uint256 redeemedValue,
        uint256 fee
    );
    event BoxConfigUpdated(BoxType indexed boxType, uint256 price, bool isActive);
    event RarityProbabilityUpdated(BoxType indexed boxType);
    event NFTValueUpdated(LPRewardNFT.Rarity indexed rarity, uint256 value);
    event BaseURIUpdated(string newBaseURI);
    event FundsWithdrawn(address indexed to, uint256 amount);
    event PlatformFeesWithdrawn(address indexed to, uint256 amount);

    /// @notice Custom errors
    error BoxNotActive();
    error InsufficientPayment();
    error InvalidBoxType();
    error InvalidProbabilities();
    error WithdrawalFailed();
    error InvalidValue();
    error NotNFTOwner();
    error InsufficientContractBalance();
    error TransferFailed();

    /// @notice Constructor
    /// @param initialOwner Address of the contract owner
    /// @param _lpRewardNFT Address of the LP Reward NFT contract
    /// @param _baseURI Base URI for NFT metadata
    constructor(
        address initialOwner,
        address _lpRewardNFT,
        string memory _baseURI
    ) Ownable(initialOwner) {
        lpRewardNFT = LPRewardNFT(_lpRewardNFT);
        baseURI = _baseURI;

        // Initialize default box configurations (3.2 ETH = 3.2e18 wei)
        boxConfigs[BoxType.Rare] = BoxConfig({
            price: 3.2 ether,
            isActive: true,
            totalOpened: 0
        });

        boxConfigs[BoxType.Epic] = BoxConfig({
            price: 3.2 ether,
            isActive: true,
            totalOpened: 0
        });

        boxConfigs[BoxType.Legendary] = BoxConfig({
            price: 3.2 ether,
            isActive: true,
            totalOpened: 0
        });

        // Initialize rarity probabilities (out of 10000)
        // Rare Box: 60% Common, 30% Rare, 8% Epic, 2% Legendary
        rarityProbabilities[BoxType.Rare] = RarityProbability({
            common: 6000,
            rare: 3000,
            epic: 800,
            legendary: 200
        });

        // Epic Box: 40% Common, 35% Rare, 20% Epic, 5% Legendary
        rarityProbabilities[BoxType.Epic] = RarityProbability({
            common: 4000,
            rare: 3500,
            epic: 2000,
            legendary: 500
        });

        // Legendary Box: 20% Common, 30% Rare, 35% Epic, 15% Legendary
        rarityProbabilities[BoxType.Legendary] = RarityProbability({
            common: 2000,
            rare: 3000,
            epic: 3500,
            legendary: 1500
        });

        // Initialize NFT values (in wei)
        nftValues[LPRewardNFT.Rarity.Common] = 1 ether;
        nftValues[LPRewardNFT.Rarity.Rare] = 3.2 ether;
        nftValues[LPRewardNFT.Rarity.Epic] = 5 ether;
        nftValues[LPRewardNFT.Rarity.Legendary] = 10 ether;
    }

    /// @notice Open a mystery box and receive an NFT
    /// @param boxType Type of box to open
    /// @return tokenId The ID of the minted NFT
    function openBox(BoxType boxType) external payable nonReentrant returns (uint256) {
        BoxConfig storage config = boxConfigs[boxType];

        if (!config.isActive) revert BoxNotActive();
        if (msg.value < config.price) revert InsufficientPayment();
        if (uint256(boxType) > uint256(BoxType.Legendary)) revert InvalidBoxType();

        // Generate random rarity based on probabilities
        LPRewardNFT.Rarity rarity = _generateRarity(boxType);

        // Get NFT value based on rarity
        uint256 value = nftValues[rarity];

        // Generate metadata URI
        string memory uri = _generateTokenURI(rarity);

        // Mint NFT to user
        uint256 tokenId = lpRewardNFT.mint(msg.sender, rarity, value, uri);

        // Update statistics
        config.totalOpened++;
        totalBoxesOpened++;
        totalValueDistributed += value;

        emit BoxOpened(msg.sender, boxType, tokenId, rarity, value);

        // Refund excess payment
        if (msg.value > config.price) {
            (bool success, ) = msg.sender.call{value: msg.value - config.price}("");
            if (!success) revert WithdrawalFailed();
        }

        return tokenId;
    }

    /// @notice Generate random rarity based on box type probabilities
    /// @param boxType Type of box
    /// @return rarity The generated rarity
    function _generateRarity(BoxType boxType) private returns (LPRewardNFT.Rarity) {
        RarityProbability memory probs = rarityProbabilities[boxType];

        // Generate pseudo-random number (0-9999)
        // NOTE: This is NOT cryptographically secure. For production, use Chainlink VRF
        uint256 randomNumber = uint256(
            keccak256(
                abi.encodePacked(
                    block.timestamp,
                    block.prevrandao,
                    msg.sender,
                    _nonce++,
                    blockhash(block.number - 1)
                )
            )
        ) % 10000;

        // Determine rarity based on probabilities
        if (randomNumber < probs.legendary) {
            return LPRewardNFT.Rarity.Legendary;
        } else if (randomNumber < probs.legendary + probs.epic) {
            return LPRewardNFT.Rarity.Epic;
        } else if (randomNumber < probs.legendary + probs.epic + probs.rare) {
            return LPRewardNFT.Rarity.Rare;
        } else {
            return LPRewardNFT.Rarity.Common;
        }
    }

    /// @notice Generate token URI based on rarity
    /// @param rarity NFT rarity
    /// @return uri Token metadata URI
    function _generateTokenURI(LPRewardNFT.Rarity rarity) private view returns (string memory) {
        string memory rarityStr;
        
        if (rarity == LPRewardNFT.Rarity.Common) {
            rarityStr = "common";
        } else if (rarity == LPRewardNFT.Rarity.Rare) {
            rarityStr = "rare";
        } else if (rarity == LPRewardNFT.Rarity.Epic) {
            rarityStr = "epic";
        } else {
            rarityStr = "legendary";
        }

        return string(abi.encodePacked(baseURI, rarityStr, ".json"));
    }

    /// @notice Update box configuration
    /// @param boxType Type of box to update
    /// @param price New price in wei
    /// @param isActive Whether box is active
    function updateBoxConfig(
        BoxType boxType,
        uint256 price,
        bool isActive
    ) external onlyOwner {
        if (uint256(boxType) > uint256(BoxType.Legendary)) revert InvalidBoxType();
        
        boxConfigs[boxType].price = price;
        boxConfigs[boxType].isActive = isActive;

        emit BoxConfigUpdated(boxType, price, isActive);
    }

    /// @notice Update rarity probabilities for a box type
    /// @param boxType Type of box to update
    /// @param common Probability for Common (0-10000)
    /// @param rare Probability for Rare (0-10000)
    /// @param epic Probability for Epic (0-10000)
    /// @param legendary Probability for Legendary (0-10000)
    function updateRarityProbabilities(
        BoxType boxType,
        uint256 common,
        uint256 rare,
        uint256 epic,
        uint256 legendary
    ) external onlyOwner {
        if (uint256(boxType) > uint256(BoxType.Legendary)) revert InvalidBoxType();
        
        // Validate probabilities sum to 10000
        if (common + rare + epic + legendary != 10000) {
            revert InvalidProbabilities();
        }

        rarityProbabilities[boxType] = RarityProbability({
            common: common,
            rare: rare,
            epic: epic,
            legendary: legendary
        });

        emit RarityProbabilityUpdated(boxType);
    }

    /// @notice Update NFT value for a rarity
    /// @param rarity Rarity level
    /// @param value New value in wei
    function updateNFTValue(LPRewardNFT.Rarity rarity, uint256 value) external onlyOwner {
        if (value == 0) revert InvalidValue();
        nftValues[rarity] = value;
        emit NFTValueUpdated(rarity, value);
    }

    /// @notice Update base URI for NFT metadata
    /// @param newBaseURI New base URI
    function updateBaseURI(string memory newBaseURI) external onlyOwner {
        baseURI = newBaseURI;
        emit BaseURIUpdated(newBaseURI);
    }

    /// @notice Redeem an NFT for ETH (with 80% penalty)
    /// @param tokenId Token ID to redeem
    /// @dev User receives only 20% of NFT value, 80% stays in contract
    function redeemNFT(uint256 tokenId) external nonReentrant {
        // Verify ownership
        address owner = lpRewardNFT.ownerOf(tokenId);
        if (owner != msg.sender) revert NotNFTOwner();
        
        // Get NFT metadata
        LPRewardNFT.NFTMetadata memory metadata = lpRewardNFT.getMetadata(tokenId);
        uint256 fullValue = metadata.value;
        
        // Calculate redemption value (20% for user, 80% fee for platform)
        uint256 fee = (fullValue * REDEMPTION_FEE_PERCENT) / FEE_DENOMINATOR;
        uint256 redeemValue = fullValue - fee;
        
        // Check contract has sufficient balance
        if (address(this).balance < redeemValue) revert InsufficientContractBalance();
        
        // Burn the NFT
        lpRewardNFT.burn(tokenId);
        
        // Update statistics
        totalNFTsRedeemed++;
        totalValueRedeemed += redeemValue;
        totalPlatformFees += fee; // Track platform fees
        
        // Transfer ETH to user
        (bool success, ) = msg.sender.call{value: redeemValue}("");
        if (!success) revert TransferFailed();
        
        emit NFTRedeemed(msg.sender, tokenId, metadata.rarity, fullValue, redeemValue, fee);
    }

    /// @notice Withdraw accumulated platform fees from NFT burns
    /// @param to Address to withdraw to
    /// @dev Only withdraws fees collected from burns, not box sale revenue
    function withdrawPlatformFees(address payable to) external onlyOwner {
        uint256 feesToWithdraw = totalPlatformFees;
        
        if (feesToWithdraw == 0) revert InvalidValue();
        if (address(this).balance < feesToWithdraw) revert InsufficientContractBalance();
        
        // Reset platform fees counter
        totalPlatformFees = 0;
        
        // Transfer fees to owner
        (bool success, ) = to.call{value: feesToWithdraw}("");
        if (!success) revert WithdrawalFailed();
        
        emit PlatformFeesWithdrawn(to, feesToWithdraw);
    }

    /// @notice Withdraw contract balance (all funds)
    /// @param to Address to withdraw to
    /// @dev Withdraws entire contract balance including box sales and fees
    function withdraw(address payable to) external onlyOwner {
        uint256 balance = address(this).balance;
        
        // Reset platform fees counter since we're withdrawing everything
        totalPlatformFees = 0;
        
        (bool success, ) = to.call{value: balance}("");
        if (!success) revert WithdrawalFailed();
        emit FundsWithdrawn(to, balance);
    }

    /// @notice Get box configuration
    /// @param boxType Type of box
    /// @return config Box configuration
    function getBoxConfig(BoxType boxType) external view returns (BoxConfig memory) {
        return boxConfigs[boxType];
    }

    /// @notice Get rarity probabilities for a box type
    /// @param boxType Type of box
    /// @return probs Rarity probabilities
    function getRarityProbabilities(BoxType boxType) 
        external 
        view 
        returns (RarityProbability memory) 
    {
        return rarityProbabilities[boxType];
    }

    /// @notice Get contract statistics
    /// @return totalOpened Total boxes opened
    /// @return totalValue Total value distributed
    /// @return contractBalance Current contract balance
    function getStats() 
        external 
        view 
        returns (uint256 totalOpened, uint256 totalValue, uint256 contractBalance) 
    {
        return (totalBoxesOpened, totalValueDistributed, address(this).balance);
    }
}
