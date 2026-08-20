// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Voting} from "../src/Voting.sol";
import {Script} from "forge-std/Script.sol";

contract Interactions is Script {
    Voting voting;

    function run() external {
        // You're using the address to tell Solidity WHICH deployed Voting contract you want to talk to...
        voting = Voting(0xA15BB66138824a1c7167f5E85b957d04Dd34E468);

        vm.startBroadcast();
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");

        voting.vote(0);
        vm.stopBroadcast();
    }
}
