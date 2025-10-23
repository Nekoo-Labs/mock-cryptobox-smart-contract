// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title LPRewardNFT
/// @notice ERC721 NFT contract for LP reward tokens with rarity system
/// @dev Implements a rarity-based NFT system with metadata URIs
contract LPRewardNFT is ERC721URIStorage, Ownable {
    /// @notice Enum representing the rarity levels of NFTs
    enum Rarity {
        Common,    // 0
        Rare,      // 1
        Epic,      // 2
        Legendary  // 3
    }

    /// @notice Struct containing NFT metadata
    struct NFTMetadata {
        Rarity rarity;
        uint256 value; // Value in wei
        uint256 mintedAt;
    }

    /// @notice Counter for token IDs
    uint256 private _tokenIdCounter;

    /// @notice Mapping from token ID to NFT metadata
    mapping(uint256 => NFTMetadata) public nftMetadata;

    /// @notice Mapping of authorized minters (e.g., MysteryBox contract)
    mapping(address => bool) public authorizedMinters;

    /// @notice Total supply of NFTs by rarity
    mapping(Rarity => uint256) public totalSupplyByRarity;

    /// @notice Events
    event NFTMinted(
        address indexed to,
        uint256 indexed tokenId,
        Rarity rarity,
        uint256 value
    );
    event NFTBurned(
        uint256 indexed tokenId,
        address indexed owner,
        Rarity rarity,
        uint256 value
    );
    event MinterAuthorized(address indexed minter);
    event MinterRevoked(address indexed minter);
    event MetadataURIUpdated(uint256 indexed tokenId, string uri);

    /// @notice Custom errors
    error UnauthorizedMinter();
    error InvalidTokenId();
    error InvalidRarity();

    /// @notice Constructor
    /// @param initialOwner Address of the contract owner
    constructor(address initialOwner) 
        ERC721("LP Reward NFT", "LPNFT") 
        Ownable(initialOwner) 
    {
        _tokenIdCounter = 1; // Start from 1
    }

    /// @notice Modifier to check if caller is authorized minter
    modifier onlyAuthorizedMinter() {
        if (!authorizedMinters[msg.sender] && msg.sender != owner()) {
            revert UnauthorizedMinter();
        }
        _;
    }

    /// @notice Authorize an address to mint NFTs
    /// @param minter Address to authorize
    function authorizeMinter(address minter) external onlyOwner {
        authorizedMinters[minter] = true;
        emit MinterAuthorized(minter);
    }

    /// @notice Revoke minting authorization from an address
    /// @param minter Address to revoke
    function revokeMinter(address minter) external onlyOwner {
        authorizedMinters[minter] = false;
        emit MinterRevoked(minter);
    }

    /// @notice Mint a new NFT with specified rarity and value
    /// @param to Address to mint the NFT to
    /// @param rarity Rarity level of the NFT
    /// @param value Value of the NFT in wei
    /// @param uri Metadata URI for the NFT
    /// @return tokenId The ID of the newly minted token
    function mint(
        address to,
        Rarity rarity,
        uint256 value,
        string memory uri
    ) external onlyAuthorizedMinter returns (uint256) {
        if (uint256(rarity) > uint256(Rarity.Legendary)) {
            revert InvalidRarity();
        }

        uint256 tokenId = _tokenIdCounter++;
        
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);

        nftMetadata[tokenId] = NFTMetadata({
            rarity: rarity,
            value: value,
            mintedAt: block.timestamp
        });

        totalSupplyByRarity[rarity]++;

        emit NFTMinted(to, tokenId, rarity, value);

        return tokenId;
    }

    /// @notice Batch mint multiple NFTs
    /// @param to Address to mint the NFTs to
    /// @param rarities Array of rarity levels
    /// @param values Array of values in wei
    /// @param uris Array of metadata URIs
    /// @return tokenIds Array of newly minted token IDs
    function batchMint(
        address to,
        Rarity[] memory rarities,
        uint256[] memory values,
        string[] memory uris
    ) external onlyAuthorizedMinter returns (uint256[] memory) {
        uint256 length = rarities.length;
        require(
            length == values.length && length == uris.length,
            "Array length mismatch"
        );

        uint256[] memory tokenIds = new uint256[](length);

        for (uint256 i = 0; i < length; i++) {
            if (uint256(rarities[i]) > uint256(Rarity.Legendary)) {
                revert InvalidRarity();
            }

            uint256 tokenId = _tokenIdCounter++;
            
            _safeMint(to, tokenId);
            _setTokenURI(tokenId, uris[i]);

            nftMetadata[tokenId] = NFTMetadata({
                rarity: rarities[i],
                value: values[i],
                mintedAt: block.timestamp
            });

            totalSupplyByRarity[rarities[i]]++;
            tokenIds[i] = tokenId;

            emit NFTMinted(to, tokenId, rarities[i], values[i]);
        }

        return tokenIds;
    }

    /// @notice Update the metadata URI for a token
    /// @param tokenId Token ID to update
    /// @param uri New metadata URI
    function updateTokenURI(uint256 tokenId, string memory uri) external onlyOwner {
        if (ownerOf(tokenId) == address(0)) {
            revert InvalidTokenId();
        }
        _setTokenURI(tokenId, uri);
        emit MetadataURIUpdated(tokenId, uri);
    }

    /// @notice Get NFT metadata for a token
    /// @param tokenId Token ID to query
    /// @return metadata NFT metadata struct
    function getMetadata(uint256 tokenId) external view returns (NFTMetadata memory) {
        if (tokenId == 0 || tokenId >= _tokenIdCounter) {
            revert InvalidTokenId();
        }
        // This will revert with ERC721NonexistentToken if token doesn't exist
        _requireOwned(tokenId);
        return nftMetadata[tokenId];
    }

    /// @notice Get all token IDs owned by an address
    /// @param owner Address to query
    /// @return tokenIds Array of token IDs
    function tokensOfOwner(address owner) external view returns (uint256[] memory) {
        uint256 balance = balanceOf(owner);
        uint256[] memory tokenIds = new uint256[](balance);
        uint256 currentIndex = 0;

        for (uint256 i = 1; i < _tokenIdCounter && currentIndex < balance; i++) {
            if (_ownerOf(i) == owner) {
                tokenIds[currentIndex++] = i;
            }
        }

        return tokenIds;
    }

    /// @notice Get the total number of minted NFTs
    /// @return Total supply
    function totalSupply() external view returns (uint256) {
        return _tokenIdCounter - 1;
    }

    /// @notice Burn an NFT (only callable by authorized contracts)
    /// @param tokenId Token ID to burn
    /// @return metadata The metadata of the burned NFT
    function burn(uint256 tokenId) external onlyAuthorizedMinter returns (NFTMetadata memory) {
        if (tokenId == 0 || tokenId >= _tokenIdCounter) {
            revert InvalidTokenId();
        }
        
        address owner = _ownerOf(tokenId);
        NFTMetadata memory metadata = nftMetadata[tokenId];
        
        // Decrease rarity supply
        totalSupplyByRarity[metadata.rarity]--;
        
        // Burn the token
        _burn(tokenId);
        
        // Delete metadata
        delete nftMetadata[tokenId];
        
        emit NFTBurned(tokenId, owner, metadata.rarity, metadata.value);
        
        return metadata;
    }

    /// @notice Get rarity name as string
    /// @param rarity Rarity enum value
    /// @return Rarity name
    function getRarityName(Rarity rarity) external pure returns (string memory) {
        if (rarity == Rarity.Common) return "Common";
        if (rarity == Rarity.Rare) return "Rare";
        if (rarity == Rarity.Epic) return "Epic";
        if (rarity == Rarity.Legendary) return "Legendary";
        return "Unknown";
    }
}
