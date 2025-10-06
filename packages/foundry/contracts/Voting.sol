// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import { console2 } from "forge-std/console2.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Voting {
    IERC20 public token;
    uint256 public votingDeadline;
    address public DRTTokenAddress;

    uint256 public votesFor;
    uint256 public votesAgainst;

    mapping(address => bool) public hasVoted;
    mapping(address => bool) public voterVote;
    mapping(address => uint256) public voterWeight;

    event VoteCasted(address voter, bool vote, uint256 weight);
    event VotesRemoved(address voter, uint256 weight);

    constructor(address _tokenAddress, uint256 _votingPeriod) {
        token = IERC20(_tokenAddress);
        votingDeadline = block.timestamp + _votingPeriod;
        DRTTokenAddress = _tokenAddress;
    }

    function vote(bool _forProposal) public {
        require(token.balanceOf(msg.sender) > 0, "You don't have any DRT tokens.");
        require(block.timestamp < votingDeadline, "Voting period has ended.");
        require(!hasVoted[msg.sender], "You have already voted.");

        uint256 weight = token.balanceOf(msg.sender);

        if (_forProposal) {
            votesFor += weight;
        } else {
            votesAgainst += weight;
        }

        hasVoted[msg.sender] = true;
        voterVote[msg.sender] = _forProposal;
        voterWeight[msg.sender] = weight;

        emit VoteCasted(msg.sender, _forProposal, weight);
    }

    function removeVotes(address _from) public {
        require(msg.sender == DRTTokenAddress, "Only the DRT token contract can call this function.");

        if (hasVoted[_from]) {
            uint256 weight = voterWeight[_from];
            bool votedFor = voterVote[_from];

            if (votedFor) {
                votesFor -= weight;
            } else {
                votesAgainst -= weight;
            }

            hasVoted[_from] = false;
            delete voterVote[_from];
            delete voterWeight[_from];

            emit VotesRemoved(_from, weight);
        }
    }

    function getResult() public view returns (bool) {
        require(block.timestamp >= votingDeadline, "Voting period is not over yet.");
        return votesFor > votesAgainst;
    }
}