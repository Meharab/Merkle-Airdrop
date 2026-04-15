// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract BadAirdrop {
    address[] public allowedAddresses;
    uint256 public amount;
    IERC20 public token;

    // Constructor would initialize allowedAddresses, token, and amount

    function airdrop(address claimer) public {
        for (uint256 i = 0; i < allowedAddresses.length; i++) {
            if (allowedAddresses[i] == claimer) {
                bool success = token.transfer(claimer, amount);
                require(success, "Token transfer failed");
                return; // Exit after successful claim
            }
        }
        // Optionally revert if not found
        revert("Not eligible for airdrop");
    }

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
    //     bool success = token.transfer(msg.sender, amount);
    //     require(success, "Token transfer failed");
    // }
}