// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {Voting} from "../src/Voting.sol";

contract TestVoting is Test {
    Voting voting;

    function setUp() public {
        voting = new Voting();
    }

    function testAddCandidate() public {
        voting.addCandidate("Alice");

        (string memory name, uint256 voteCount) = voting.candidates(0);

        assertEq(name, "Alice");
        assertEq(voteCount, 0);
    }

    function testVoteCandidate() public {
        voting.addCandidate("Alice");
        voting.vote(0);

        (, uint256 voteCount) = voting.candidates(0);
        assertEq(voteCount, 1);

        // Check that the voter has voted
        bool hasVoted = voting.hasVoted(address(this));
        assertTrue(hasVoted);
    }

    function testUserCannotVoteTwice() public {
        voting.addCandidate("Alice");
        voting.vote(0);

        vm.expectRevert("You have already voted");
        voting.vote(0);
    }

    function testCannotVoteForInvalidCandidate() public {
        voting.addCandidate("Alice");

        vm.expectRevert("Invalid candidate index");
        voting.vote(1); // Invalid candidate index
    }

    function testGetCandidate() public {
        voting.addCandidate("Alice");
        voting.vote(0);

        (string memory name, uint256 voteCount) = voting.getCandidate(0);
        assertEq(name, "Alice");
        assertEq(voteCount, 1);
    }

    function testGetWinner() public {
        voting.addCandidate("Alice");

        voting.vote(0);

        string memory winner = voting.getWinner();
        assertEq(winner, "Alice");
    }

    function testGetWinnerWithMultipleCandidates() public {
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");
        voting.addCandidate("Charlie");

        address voter1 = makeAddr("voter1");
        address voter2 = makeAddr("voter2");
        address voter3 = makeAddr("voter3");
        address voter4 = makeAddr("voter4");

        vm.prank(voter1);
        voting.vote(0); // Alice

        vm.prank(voter2);
        voting.vote(1); // Bob

        vm.prank(voter3);
        voting.vote(1); // Bob

        vm.prank(voter4);
        voting.vote(2); // Charlie

        string memory winner = voting.getWinner();
        assertEq(winner, "Bob");
    }

    function testGetWinnerWithNoCandidates() public {
        string memory winner = voting.getWinner();

        assertEq(winner, "No candidates available");
    }

    function testOwnerCanAddCandidates() public {
        voting.addCandidate("Alice");
        (string memory name, uint256 voteCount) = voting.candidates(0);

        assertEq(name, "Alice");
        assertEq(voteCount, 0);
    }

    function testNonOwnerCannotAddCandidates() public {
        address user = makeAddr("user");

        vm.prank(user);

        vm.expectRevert("Not Owner");
        voting.addCandidate("Bob");
    }

    function testGetCandidateWithInvalidIndex() public {
        voting.addCandidate("Alice");

        vm.expectRevert("Invalid candidate index");
        voting.getCandidate(1); // Invalid candidate index
    }

    function testIntegrationFullVotingFlow() public {
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");

        address voter1 = makeAddr("voter1");
        address voter2 = makeAddr("voter2");
        address voter3 = makeAddr("voter3");

        vm.prank(voter1);
        voting.vote(0);

        vm.prank(voter2);
        voting.vote(1);

        vm.prank(voter3);
        voting.vote(0);

        (string memory nameAlice, uint256 voteCountAlice) = voting.getCandidate(
            0
        );
        (string memory nameBob, uint256 voteCountBob) = voting.getCandidate(1);

        string memory winner = voting.getWinner();
        assertEq(nameAlice, winner);
        assertEq(voteCountAlice, 2);
    }
}
