// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {LPRewardNFT} from "src/LPRewardNFT.sol";

contract LPRewardNFTTest is Test {
    LPRewardNFT public nft;
    address public owner;
    address public minter;
    address public user;

    event NFTMinted(
        address indexed to,
        uint256 indexed tokenId,
        LPRewardNFT.Rarity rarity,
        uint256 value
    );
    event MinterAuthorized(address indexed minter);
    event MinterRevoked(address indexed minter);

    function setUp() external {
        owner = makeAddr("owner");
        minter = makeAddr("minter");
        user = makeAddr("user");

        nft = new LPRewardNFT(owner);
    }

    // ============ Constructor Tests ============

    function test_Constructor() public view {
        assertEq(nft.name(), "LP Reward NFT");
        assertEq(nft.symbol(), "LPNFT");
        assertEq(nft.owner(), owner);
        assertEq(nft.totalSupply(), 0);
    }

    // ============ Authorization Tests ============

    function test_AuthorizeMinter() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, false);
        emit MinterAuthorized(minter);
        nft.authorizeMinter(minter);

        assertTrue(nft.authorizedMinters(minter));
    }

    function test_RevertWhen_NonOwnerAuthorizesMinter() public {
        vm.prank(user);
        vm.expectRevert();
        nft.authorizeMinter(minter);
    }

    function test_RevokeMinter() public {
        vm.startPrank(owner);
        nft.authorizeMinter(minter);
        
        vm.expectEmit(true, false, false, false);
        emit MinterRevoked(minter);
        nft.revokeMinter(minter);
        vm.stopPrank();

        assertFalse(nft.authorizedMinters(minter));
    }

    // ============ Minting Tests ============

    function test_Mint_AsOwner() public {
        vm.prank(owner);
        vm.expectEmit(true, true, false, true);
        emit NFTMinted(user, 1, LPRewardNFT.Rarity.Rare, 3.2 ether);
        
        uint256 tokenId = nft.mint(
            user,
            LPRewardNFT.Rarity.Rare,
            3.2 ether,
            "ipfs://rare.json"
        );

        assertEq(tokenId, 1);
        assertEq(nft.ownerOf(tokenId), user);
        assertEq(nft.balanceOf(user), 1);
        assertEq(nft.totalSupply(), 1);
        assertEq(nft.totalSupplyByRarity(LPRewardNFT.Rarity.Rare), 1);
    }

    function test_Mint_AsAuthorizedMinter() public {
        vm.prank(owner);
        nft.authorizeMinter(minter);

        vm.prank(minter);
        uint256 tokenId = nft.mint(
            user,
            LPRewardNFT.Rarity.Epic,
            5 ether,
            "ipfs://epic.json"
        );

        assertEq(tokenId, 1);
        assertEq(nft.ownerOf(tokenId), user);
    }

    function test_RevertWhen_UnauthorizedMinterMints() public {
        vm.prank(user);
        vm.expectRevert(LPRewardNFT.UnauthorizedMinter.selector);
        nft.mint(user, LPRewardNFT.Rarity.Common, 1 ether, "ipfs://common.json");
    }

    function test_RevertWhen_InvalidRarity() public {
        vm.prank(owner);
        vm.expectRevert(LPRewardNFT.InvalidRarity.selector);
        // Use assembly to bypass enum validation
        bytes memory data = abi.encodeWithSelector(
            nft.mint.selector,
            user,
            uint8(4), // Invalid rarity value
            1 ether,
            "ipfs://invalid.json"
        );
        (bool success, ) = address(nft).call(data);
        require(!success, "Should have reverted");
    }

    function test_Mint_AllRarities() public {
        vm.startPrank(owner);

        // Common
        uint256 tokenId1 = nft.mint(user, LPRewardNFT.Rarity.Common, 1 ether, "common.json");
        assertEq(nft.totalSupplyByRarity(LPRewardNFT.Rarity.Common), 1);

        // Rare
        uint256 tokenId2 = nft.mint(user, LPRewardNFT.Rarity.Rare, 3.2 ether, "rare.json");
        assertEq(nft.totalSupplyByRarity(LPRewardNFT.Rarity.Rare), 1);

        // Epic
        uint256 tokenId3 = nft.mint(user, LPRewardNFT.Rarity.Epic, 5 ether, "epic.json");
        assertEq(nft.totalSupplyByRarity(LPRewardNFT.Rarity.Epic), 1);

        // Legendary
        uint256 tokenId4 = nft.mint(user, LPRewardNFT.Rarity.Legendary, 10 ether, "legendary.json");
        assertEq(nft.totalSupplyByRarity(LPRewardNFT.Rarity.Legendary), 1);

        vm.stopPrank();

        assertEq(nft.totalSupply(), 4);
        assertEq(nft.balanceOf(user), 4);
    }

    // ============ Batch Minting Tests ============

    function test_BatchMint() public {
        LPRewardNFT.Rarity[] memory rarities = new LPRewardNFT.Rarity[](3);
        rarities[0] = LPRewardNFT.Rarity.Common;
        rarities[1] = LPRewardNFT.Rarity.Rare;
        rarities[2] = LPRewardNFT.Rarity.Epic;

        uint256[] memory values = new uint256[](3);
        values[0] = 1 ether;
        values[1] = 3.2 ether;
        values[2] = 5 ether;

        string[] memory uris = new string[](3);
        uris[0] = "common.json";
        uris[1] = "rare.json";
        uris[2] = "epic.json";

        vm.prank(owner);
        uint256[] memory tokenIds = nft.batchMint(user, rarities, values, uris);

        assertEq(tokenIds.length, 3);
        assertEq(nft.balanceOf(user), 3);
        assertEq(nft.totalSupply(), 3);
        assertEq(tokenIds[0], 1);
        assertEq(tokenIds[1], 2);
        assertEq(tokenIds[2], 3);
    }

    function test_RevertWhen_BatchMintArrayLengthMismatch() public {
        LPRewardNFT.Rarity[] memory rarities = new LPRewardNFT.Rarity[](2);
        uint256[] memory values = new uint256[](3);
        string[] memory uris = new string[](2);

        vm.prank(owner);
        vm.expectRevert("Array length mismatch");
        nft.batchMint(user, rarities, values, uris);
    }

    // ============ Metadata Tests ============

    function test_GetMetadata() public {
        vm.prank(owner);
        uint256 tokenId = nft.mint(
            user,
            LPRewardNFT.Rarity.Legendary,
            10 ether,
            "legendary.json"
        );

        LPRewardNFT.NFTMetadata memory metadata = nft.getMetadata(tokenId);
        assertEq(uint256(metadata.rarity), uint256(LPRewardNFT.Rarity.Legendary));
        assertEq(metadata.value, 10 ether);
        assertEq(metadata.mintedAt, block.timestamp);
    }

    function test_RevertWhen_GetMetadataInvalidToken() public {
        vm.expectRevert(LPRewardNFT.InvalidTokenId.selector);
        nft.getMetadata(999);
    }
    
    function test_RevertWhen_GetMetadataZeroToken() public {
        vm.expectRevert(LPRewardNFT.InvalidTokenId.selector);
        nft.getMetadata(0);
    }

    function test_UpdateTokenURI() public {
        vm.prank(owner);
        uint256 tokenId = nft.mint(user, LPRewardNFT.Rarity.Rare, 3.2 ether, "old.json");

        vm.prank(owner);
        nft.updateTokenURI(tokenId, "new.json");

        assertEq(nft.tokenURI(tokenId), "new.json");
    }

    function test_RevertWhen_NonOwnerUpdatesTokenURI() public {
        vm.prank(owner);
        uint256 tokenId = nft.mint(user, LPRewardNFT.Rarity.Rare, 3.2 ether, "old.json");

        vm.prank(user);
        vm.expectRevert();
        nft.updateTokenURI(tokenId, "new.json");
    }

    // ============ Query Tests ============

    function test_TokensOfOwner() public {
        vm.startPrank(owner);
        nft.mint(user, LPRewardNFT.Rarity.Common, 1 ether, "1.json");
        nft.mint(user, LPRewardNFT.Rarity.Rare, 3.2 ether, "2.json");
        nft.mint(user, LPRewardNFT.Rarity.Epic, 5 ether, "3.json");
        vm.stopPrank();

        uint256[] memory tokens = nft.tokensOfOwner(user);
        assertEq(tokens.length, 3);
        assertEq(tokens[0], 1);
        assertEq(tokens[1], 2);
        assertEq(tokens[2], 3);
    }

    function test_TokensOfOwner_EmptyBalance() public view {
        uint256[] memory tokens = nft.tokensOfOwner(user);
        assertEq(tokens.length, 0);
    }

    function test_GetRarityName() public view {
        assertEq(nft.getRarityName(LPRewardNFT.Rarity.Common), "Common");
        assertEq(nft.getRarityName(LPRewardNFT.Rarity.Rare), "Rare");
        assertEq(nft.getRarityName(LPRewardNFT.Rarity.Epic), "Epic");
        assertEq(nft.getRarityName(LPRewardNFT.Rarity.Legendary), "Legendary");
    }

    // ============ Fuzz Tests ============

    function testFuzz_Mint(address to, uint96 value) public {
        vm.assume(to != address(0));
        vm.assume(value > 0);
        // Exclude contract addresses that can't receive ERC721
        vm.assume(to.code.length == 0);

        vm.prank(owner);
        uint256 tokenId = nft.mint(
            to,
            LPRewardNFT.Rarity.Common,
            value,
            "fuzz.json"
        );

        assertEq(nft.ownerOf(tokenId), to);
        assertEq(nft.balanceOf(to), 1);
        
        LPRewardNFT.NFTMetadata memory metadata = nft.getMetadata(tokenId);
        assertEq(metadata.value, value);
    }

    function testFuzz_BatchMint(uint8 count) public {
        count = uint8(bound(count, 1, 50)); // Limit to reasonable size

        LPRewardNFT.Rarity[] memory rarities = new LPRewardNFT.Rarity[](count);
        uint256[] memory values = new uint256[](count);
        string[] memory uris = new string[](count);

        for (uint256 i = 0; i < count; i++) {
            rarities[i] = LPRewardNFT.Rarity(i % 4);
            values[i] = (i + 1) * 1 ether;
            uris[i] = "fuzz.json";
        }

        vm.prank(owner);
        uint256[] memory tokenIds = nft.batchMint(user, rarities, values, uris);

        assertEq(tokenIds.length, count);
        assertEq(nft.balanceOf(user), count);
        assertEq(nft.totalSupply(), count);
    }
}
