// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract MerkleAirdrop {
    // Purpose:
    // 1. Manage a list of addresses and corresponding token amounts eligible for the airdrop.
    // 2. Provide a mechanism for eligible users to claim their allocated tokens.

    // In MerkleAirdrop.sol (illustrative, not the recommended approach)
    // address[] public claimants;
    // mapping(address => uint256) public claimAmounts; // Storing amounts
    // mapping(address => bool) public hasClaimed;
    
    // function claim() external {
    //     bool isEligible = false;
    //     // This loop is problematic
    //     for (uint i = 0; i < claimants.length; i++) {
    //         if (claimants[i] == msg.sender) {
    //             isEligible = true;
    //             break;
    //         }
    //     }
    //     require(isEligible, "Not eligible for airdrop");
    //     require(!hasClaimed[msg.sender], "Already claimed");
    
    //     uint256 amount = claimAmounts[msg.sender];
    //     hasClaimed[msg.sender] = true;
    //     // Transfer ERC20 tokens (e.g., bagelToken.transfer(msg.sender, amount));
    // }
}