// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {DragonCurves} from "../src/DragonCurves.sol";

contract DeployScript is Script {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        DragonCurves dragon = new DragonCurves();
        
        console2.log("DragonCurves deployed at:", address(dragon));
        console2.log("Name:", dragon.name());
        console2.log("Symbol:", dragon.symbol());
        console2.log("Max Supply:", dragon.MAX_SUPPLY());
        
        vm.stopBroadcast();
    }
}
