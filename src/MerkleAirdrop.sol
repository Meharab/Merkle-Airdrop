// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { IERC20, SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { MerkleProof } from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";

contract MerkleAirdrop {
    // Purpose:
    // 1. Manage a list of addresses and corresponding token amounts eligible for the airdrop.
    // 2. Provide a mechanism for eligible users to claim their allocated tokens.

    // Errors
    error MerkleAirdrop_InvalidProof();
    error MerkleAirdrop_AlreadyClaimed(); // Added error for clarity

    using SafeERC20 for IERC20;

    // State Variables
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;
    mapping(address claimant => bool) private s_hasClaimed; // Tracks claimed addresses

    // Events
    event Claim(address indexed account, uint256 amount);

    constructor(bytes32 merkleRoot, IERC20 airdropToken) {
        i_merkleRoot = merkleRoot;
        i_airdropToken = airdropToken;
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof) external {
        // CHECK 1: Has this account already claimed?
        if (s_hasClaimed[account]) {
            revert MerkleAirdrop_AlreadyClaimed();
        }

        // CHECK 2: Is the Merkle proof valid for this account and amount?
        // 1. Calculate the leaf node hash
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));

        // 2. Verify the Merkle Proof
        if (!MerkleProof.verify(merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop_InvalidProof();
        }

        // EFFECT: Update state to mark this account as claimed.
        // This is done BEFORE the external call to prevent reentrancy.
        s_hasClaimed[account] = true;

        // INTERACTION: Emit event and transfer tokens.
        // 3. Emit event
        emit Claim(account, amount);

        // 4. Transfer tokens
        i_airdropToken.safeTransfer(account, amount);
    }

    // In MerkleAirdrop.sol
    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }

    // In MerkleAirdrop.sol
    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    }
}