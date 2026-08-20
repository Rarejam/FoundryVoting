// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

contract Voting {
    address public immutable i_owner;

    constructor() {
        i_owner = msg.sender;
    }

    struct Candidate {
        string name;
        uint256 voteCount;
    }

    Candidate[] public candidates;
    mapping(address => bool) public hasVoted;

    function addCandidate(string calldata name) public {
        require(msg.sender == i_owner, "Not Owner");
        candidates.push(Candidate({name: name, voteCount: 0}));
    }

    function vote(uint256 candidateIndex) public {
        require(candidateIndex < candidates.length, "Invalid candidate index");
        require(
            /* if */ hasVoted[msg.sender] == false,
            /* else */ "You have already voted"
        );
        candidates[candidateIndex].voteCount++;
        hasVoted[msg.sender] = true;
    }

    function getCandidate(
        uint256 candidateIndex
    ) public view returns (string memory name, uint256 voteCount) {
        require(candidateIndex < candidates.length, "Invalid candidate index");
        Candidate memory candidate = candidates[candidateIndex];
        return (candidate.name, candidate.voteCount);
    }

    function getWinner() public view returns (string memory) {
        if (candidates.length == 0) {
            return "No candidates available";
        }

        uint256 winnerIndex = 0;
        uint256 highestVoteCount = 0;

        for (uint256 i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > highestVoteCount) {
                highestVoteCount = candidates[i].voteCount;
                winnerIndex = i;
            }
        }
        return candidates[winnerIndex].name;
    }
}
