// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Voting} from "../src/Voting.sol";
import {Script} from "forge-std/Script.sol";

contract DeployVoting is Script {
    function run() external {
        vm.startBroadcast();
        new Voting();
        vm.stopBroadcast();
    }
}
