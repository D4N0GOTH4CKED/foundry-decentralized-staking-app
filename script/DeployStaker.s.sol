// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Staker} from "src/Staker.sol";
import {ExampleExternalContract} from "src/ExampleExternalContract.sol";
import "forge-std/Script.sol";


contract DeployStaker is Script {
    function run() external {
        // vm.startBroadcast();
        // ExampleExternalContract exampleExternalContract = new ExampleExternalContract();
        // Staker staker = new Staker(address(exampleExternalContract));
        // vm.stopBroadcast();
    }
}