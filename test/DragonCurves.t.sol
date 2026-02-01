// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {DragonCurves} from "../src/DragonCurves.sol";

contract DragonCurvesTest is Test {
    DragonCurves public dragon;
    address public user = address(0x1234);

    function setUp() public {
        dragon = new DragonCurves();
        vm.deal(user, 1 ether);
    }

    function test_Mint() public {
        vm.prank(user);
        dragon.mint(1);
        
        assertEq(dragon.ownerOf(1), user);
        assertEq(dragon.totalSupply(), 1);
    }

    function test_MintAll() public {
        vm.startPrank(user);
        for (uint256 i = 1; i <= 12; i++) {
            dragon.mint(i);
        }
        vm.stopPrank();
        
        assertEq(dragon.totalSupply(), 12);
    }

    function test_RevertDoubleMint() public {
        vm.startPrank(user);
        dragon.mint(1);
        
        vm.expectRevert(DragonCurves.AlreadyMinted.selector);
        dragon.mint(1);
        vm.stopPrank();
    }

    function test_RevertInvalidTokenId() public {
        vm.prank(user);
        vm.expectRevert(DragonCurves.InvalidTokenId.selector);
        dragon.mint(0);
        
        vm.prank(user);
        vm.expectRevert(DragonCurves.InvalidTokenId.selector);
        dragon.mint(13);
    }

    function test_GenerateInstructions() public view {
        // Iteration 0: F
        bytes memory i0 = dragon.generateInstructions(0);
        assertEq(string(i0), "F");
        
        // Iteration 1: F+G
        bytes memory i1 = dragon.generateInstructions(1);
        assertEq(string(i1), "F+G");
        
        // Iteration 2: F+G+F-G
        bytes memory i2 = dragon.generateInstructions(2);
        assertEq(string(i2), "F+G+F-G");
        
        // Iteration 3: F+G+F-G+F+G-F-G
        bytes memory i3 = dragon.generateInstructions(3);
        assertEq(string(i3), "F+G+F-G+F+G-F-G");
    }

    function test_GenerateSVG() public view {
        string memory svg = dragon.generateSVG(1);
        
        // Should contain SVG tags
        assertTrue(bytes(svg).length > 0);
        
        // Log for visual inspection
        console2.log("SVG for iteration 1:");
        console2.log(svg);
    }

    function test_TokenURI() public {
        vm.prank(user);
        dragon.mint(3);
        
        string memory uri = dragon.tokenURI(3);
        
        // Should be base64 encoded data URI
        assertTrue(bytes(uri).length > 0);
        
        console2.log("Token URI for #3:");
        console2.log(uri);
    }

    function test_TokenURIRevertNotMinted() public {
        vm.expectRevert(DragonCurves.InvalidTokenId.selector);
        dragon.tokenURI(1);
    }

    function test_GasEstimates() public {
        vm.startPrank(user);
        
        // Test gas for different iteration depths
        uint256 gasBefore;
        uint256 gasUsed;
        
        for (uint256 i = 1; i <= 12; i++) {
            gasBefore = gasleft();
            dragon.mint(i);
            gasUsed = gasBefore - gasleft();
            console2.log("Gas for minting iteration", i, ":", gasUsed);
        }
        
        vm.stopPrank();
    }
}
