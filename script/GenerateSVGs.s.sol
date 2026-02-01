// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {DragonCurves} from "../src/DragonCurves.sol";

contract GenerateSVGsScript is Script {
    function run() public {
        DragonCurves dragon = new DragonCurves();
        
        // Generate SVGs for iterations 1-8 (higher iterations are very large)
        for (uint256 i = 1; i <= 8; i++) {
            string memory svg = dragon.generateSVG(i);
            string memory filename = string(abi.encodePacked("samples/dragon_", vm.toString(i), ".svg"));
            vm.writeFile(filename, svg);
            console2.log("Generated:", filename);
        }
    }
}
