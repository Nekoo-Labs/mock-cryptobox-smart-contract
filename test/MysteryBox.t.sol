// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MysteryBox} from "src/MysteryBox.sol";
import {LPRewardNFT} from "src/LPRewardNFT.sol";

contract MysteryBoxTest is Test {
    MysteryBox public mysteryBox;
    LPRewardNFT public nft;
    address public owner;
    address public user;

    string constant BASE_URI = "https://api.cryptobox.io/metadata/";

    event BoxOpened(
        address indexed user,
        MysteryBox.BoxType indexed boxType,
        uint256 indexed tokenId,
        LPRewardNFT.Rarity rarity,
        uint256 value
    );

    function setUp() external {
        owner = makeAddr("owner");
        user = makeAddr("user");

        nft = new LPRewardNFT(owner);
        mysteryBox = new MysteryBox(owner, address(nft), BASE_URI);
        
        vm.prank(owner);
        nft.authorizeMinter(address(mysteryBox));

        // Fund user
        vm.deal(user, 100 ether);
    }

    // ============ Constructor Tests ============

    function test_Constructor() public view {
        assertEq(mysteryBox.owner(), owner);
        assertEq(address(mysteryBox.lpRewardNFT()), address(nft));
        assertEq(mysteryBox.baseURI(), BASE_URI);
        assertEq(mysteryBox.totalBoxesOpened(), 0);
        assertEq(mysteryBox.totalValueDistributed(), 0);
    }

    function test_DefaultBoxConfigurations() public view {
        MysteryBox.BoxConfig memory rareBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        assertEq(rareBox.price, 3.2 ether);
        assertTrue(rareBox.isActive);
        assertEq(rareBox.totalOpened, 0);

        MysteryBox.BoxConfig memory epicBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Epic);
        assertEq(epicBox.price, 3.2 ether);
        assertTrue(epicBox.isActive);

        MysteryBox.BoxConfig memory legendaryBox = mysteryBox.getBoxConfig(MysteryBox.BoxType.Legendary);
        assertEq(legendaryBox.price, 3.2 ether);
        assertTrue(legendaryBox.isActive);
    }

    function test_DefaultRarityProbabilities() public view {
        // Rare Box probabilities
        MysteryBox.RarityProbability memory rareProbs = mysteryBox.getRarityProbabilities(
            MysteryBox.BoxType.Rare
        );
        assertEq(rareProbs.common, 6000);
        assertEq(rareProbs.rare, 3000);
        assertEq(rareProbs.epic, 800);
        assertEq(rareProbs.legendary, 200);

        // Epic Box probabilities
        MysteryBox.RarityProbability memory epicProbs = mysteryBox.getRarityProbabilities(
            MysteryBox.BoxType.Epic
        );
        assertEq(epicProbs.common, 4000);
        assertEq(epicProbs.rare, 3500);
        assertEq(epicProbs.epic, 2000);
        assertEq(epicProbs.legendary, 500);

        // Legendary Box probabilities
        MysteryBox.RarityProbability memory legendaryProbs = mysteryBox.getRarityProbabilities(
            MysteryBox.BoxType.Legendary
        );
        assertEq(legendaryProbs.common, 2000);
        assertEq(legendaryProbs.rare, 3000);
        assertEq(legendaryProbs.epic, 3500);
        assertEq(legendaryProbs.legendary, 1500);
    }

    function test_DefaultNFTValues() public view {
        assertEq(mysteryBox.nftValues(LPRewardNFT.Rarity.Common), 1 ether);
        assertEq(mysteryBox.nftValues(LPRewardNFT.Rarity.Rare), 3.2 ether);
        assertEq(mysteryBox.nftValues(LPRewardNFT.Rarity.Epic), 5 ether);
        assertEq(mysteryBox.nftValues(LPRewardNFT.Rarity.Legendary), 10 ether);
    }

    // ============ Box Opening Tests ============

    function test_OpenBox_RareBox() public {
        vm.prank(user);
        uint256 tokenId = mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);

        assertEq(nft.ownerOf(tokenId), user);
        assertEq(nft.balanceOf(user), 1);
        assertEq(mysteryBox.totalBoxesOpened(), 1);

        MysteryBox.BoxConfig memory config = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        assertEq(config.totalOpened, 1);
    }

    function test_OpenBox_EpicBox() public {
        vm.prank(user);
        uint256 tokenId = mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Epic);

        assertEq(nft.ownerOf(tokenId), user);
        assertEq(mysteryBox.totalBoxesOpened(), 1);
    }

    function test_OpenBox_LegendaryBox() public {
        vm.prank(user);
        uint256 tokenId = mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Legendary);

        assertEq(nft.ownerOf(tokenId), user);
        assertEq(mysteryBox.totalBoxesOpened(), 1);
    }

    function test_OpenBox_EmitsEvent() public {
        vm.prank(user);
        vm.expectEmit(true, true, false, false);
        emit BoxOpened(user, MysteryBox.BoxType.Rare, 1, LPRewardNFT.Rarity.Common, 0);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);
    }

    function test_OpenBox_RefundsExcessPayment() public {
        uint256 balanceBefore = user.balance;
        
        vm.prank(user);
        mysteryBox.openBox{value: 5 ether}(MysteryBox.BoxType.Rare);

        uint256 balanceAfter = user.balance;
        assertEq(balanceBefore - balanceAfter, 3.2 ether);
    }

    function test_OpenBox_MultipleBoxes() public {
        vm.startPrank(user);
        
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Epic);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Legendary);
        
        vm.stopPrank();

        assertEq(nft.balanceOf(user), 3);
        assertEq(mysteryBox.totalBoxesOpened(), 3);
    }

    function test_RevertWhen_InsufficientPayment() public {
        vm.prank(user);
        vm.expectRevert(MysteryBox.InsufficientPayment.selector);
        mysteryBox.openBox{value: 1 ether}(MysteryBox.BoxType.Rare);
    }

    function test_RevertWhen_BoxNotActive() public {
        vm.prank(owner);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Rare, 3.2 ether, false);

        vm.prank(user);
        vm.expectRevert(MysteryBox.BoxNotActive.selector);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);
    }

    function test_RevertWhen_InvalidBoxType() public {
        vm.prank(user);
        vm.expectRevert(MysteryBox.InvalidBoxType.selector);
        // Use low-level call to bypass enum validation
        bytes memory data = abi.encodeWithSelector(
            mysteryBox.openBox.selector,
            uint8(3) // Invalid box type
        );
        (bool success, ) = address(mysteryBox).call{value: 3.2 ether}(data);
        require(!success, "Should have reverted");
    }

    // ============ Configuration Tests ============

    function test_UpdateBoxConfig() public {
        vm.prank(owner);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Rare, 5 ether, false);

        MysteryBox.BoxConfig memory config = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        assertEq(config.price, 5 ether);
        assertFalse(config.isActive);
    }

    function test_RevertWhen_NonOwnerUpdatesBoxConfig() public {
        vm.prank(user);
        vm.expectRevert();
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Rare, 5 ether, false);
    }

    function test_UpdateRarityProbabilities() public {
        vm.prank(owner);
        mysteryBox.updateRarityProbabilities(
            MysteryBox.BoxType.Rare,
            5000, // common
            3000, // rare
            1500, // epic
            500   // legendary
        );

        MysteryBox.RarityProbability memory probs = mysteryBox.getRarityProbabilities(
            MysteryBox.BoxType.Rare
        );
        assertEq(probs.common, 5000);
        assertEq(probs.rare, 3000);
        assertEq(probs.epic, 1500);
        assertEq(probs.legendary, 500);
    }

    function test_RevertWhen_InvalidProbabilities() public {
        vm.prank(owner);
        vm.expectRevert(MysteryBox.InvalidProbabilities.selector);
        mysteryBox.updateRarityProbabilities(
            MysteryBox.BoxType.Rare,
            5000,
            3000,
            1500,
            600 // Sum != 10000
        );
    }

    function test_UpdateNFTValue() public {
        vm.prank(owner);
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Common, 2 ether);

        assertEq(mysteryBox.nftValues(LPRewardNFT.Rarity.Common), 2 ether);
    }

    function test_RevertWhen_UpdateNFTValueToZero() public {
        vm.prank(owner);
        vm.expectRevert(MysteryBox.InvalidValue.selector);
        mysteryBox.updateNFTValue(LPRewardNFT.Rarity.Common, 0);
    }

    function test_UpdateBaseURI() public {
        string memory newURI = "https://new-api.cryptobox.io/metadata/";
        
        vm.prank(owner);
        mysteryBox.updateBaseURI(newURI);

        assertEq(mysteryBox.baseURI(), newURI);
    }

    // ============ Withdrawal Tests ============

    function test_Withdraw() public {
        // Open some boxes to fund contract
        vm.prank(user);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);

        uint256 contractBalance = address(mysteryBox).balance;
        assertEq(contractBalance, 3.2 ether);

        address payable recipient = payable(makeAddr("recipient"));
        uint256 balanceBefore = recipient.balance;

        vm.prank(owner);
        mysteryBox.withdraw(recipient);

        assertEq(recipient.balance, balanceBefore + contractBalance);
        assertEq(address(mysteryBox).balance, 0);
    }

    function test_RevertWhen_NonOwnerWithdraws() public {
        vm.prank(user);
        vm.expectRevert();
        mysteryBox.withdraw(payable(user));
    }

    // ============ Statistics Tests ============

    function test_GetStats() public {
        vm.prank(user);
        mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);

        (uint256 totalOpened, uint256 totalValue, uint256 contractBalance) = mysteryBox.getStats();
        
        assertEq(totalOpened, 1);
        assertGt(totalValue, 0); // Value depends on random rarity
        assertEq(contractBalance, 3.2 ether);
    }

    // ============ Fuzz Tests ============

    function testFuzz_OpenBox(uint96 payment) public {
        payment = uint96(bound(payment, 3.2 ether, 100 ether));

        uint256 balanceBefore = user.balance;
        
        vm.prank(user);
        uint256 tokenId = mysteryBox.openBox{value: payment}(MysteryBox.BoxType.Rare);

        assertEq(nft.ownerOf(tokenId), user);
        assertEq(balanceBefore - user.balance, 3.2 ether); // Only charged box price
    }

    function testFuzz_OpenMultipleBoxes(uint8 count) public {
        count = uint8(bound(count, 1, 20));

        vm.startPrank(user);
        for (uint256 i = 0; i < count; i++) {
            mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);
        }
        vm.stopPrank();

        assertEq(nft.balanceOf(user), count);
        assertEq(mysteryBox.totalBoxesOpened(), count);
    }

    function testFuzz_UpdateBoxPrice(uint96 newPrice) public {
        newPrice = uint96(bound(newPrice, 0.1 ether, 1000 ether));

        vm.prank(owner);
        mysteryBox.updateBoxConfig(MysteryBox.BoxType.Rare, newPrice, true);

        MysteryBox.BoxConfig memory config = mysteryBox.getBoxConfig(MysteryBox.BoxType.Rare);
        assertEq(config.price, newPrice);

        // Test opening with new price - ensure user has enough balance
        if (newPrice > user.balance) {
            vm.deal(user, newPrice);
        }
        
        vm.prank(user);
        mysteryBox.openBox{value: newPrice}(MysteryBox.BoxType.Rare);
    }

    // ============ Randomness Distribution Tests ============

    function test_RandomnessDistribution() public {
        uint256 iterations = 20; // Reduced to avoid gas limits
        uint256[4] memory rarityCounts; // Common, Rare, Epic, Legendary

        for (uint256 i = 0; i < iterations; i++) {
            vm.prank(user);
            uint256 tokenId = mysteryBox.openBox{value: 3.2 ether}(MysteryBox.BoxType.Rare);
            LPRewardNFT.NFTMetadata memory metadata = nft.getMetadata(tokenId);
            rarityCounts[uint256(metadata.rarity)]++;
            
            // Advance block to change randomness
            vm.roll(block.number + 1);
            vm.warp(block.timestamp + 1);
        }

        // Verify we got some distribution (not all same rarity)
        uint256 nonZeroCount = 0;
        for (uint256 i = 0; i < 4; i++) {
            if (rarityCounts[i] > 0) nonZeroCount++;
        }
        
        // Should have at least 2 different rarities in 20 boxes
        assertGe(nonZeroCount, 2);

        console.log("Rarity Distribution (20 boxes):");
        console.log("Common:", rarityCounts[0]);
        console.log("Rare:", rarityCounts[1]);
        console.log("Epic:", rarityCounts[2]);
        console.log("Legendary:", rarityCounts[3]);
    }
}
