// script/Interact.s.sol
pragma solidity ^0.8.24; // Or your compatible version

import { Script } from "forge-std/Script.sol";
import { DevOpsTools } from "foundry-devops/src/DevOpsTools.sol"; // Utility for deployment lookups
import { MerkleAirdrop } from "../src/MerkleAirdrop.sol"; // Path to your MerkleAirdrop contract

contract ClaimAirdrop is Script {
    // Constants for the claim
    address CLAIMING_ADDRESS = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; // Anvil's first default account
    uint256 CLAIMING_AMOUNT = 25 * 1e18; // 25 tokens, assuming 18 decimals
    bytes32 PROOF_ONE = 0xd1445c931158119b00449ffcac3c947d028c0c359c34a6646d95962b3b55c6ad; // Example Merkle proof element
    bytes32 PROOF_TWO = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576; // Example Merkle proof element
    bytes32[] proof = [PROOF_ONE, PROOF_TWO];
    // Signature from CLAIMING_ADDRESS authorizing this claim
    bytes private SIGNATURE = hex"fb2270e6f23fb5fe924848c0f4be8a4e9b077c3ad0b1333cc60b5debc511602a2a06c24085d807c830bad8baedc536"; // Example signature 

    function run() external {
        // Retrieve the address of the most recently deployed MerkleAirdrop contract
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("MerkleAirdrop", block.chainid);
        MerkleAirdrop merkleAirdrop = MerkleAirdrop(mostRecentlyDeployed);

        // Begin broadcasting transactions to the network
        vm.startBroadcast();

        // Split the signature into its v, r, s components
        (uint8 v, bytes32 r, bytes32 s) = splitSignature(SIGNATURE);

        // Call the claim function on the MerkleAirdrop contract
        merkleAirdrop.claim(CLAIMING_ADDRESS, CLAIMING_AMOUNT, proof, v, r, s);

        // Stop broadcasting transactions
        vm.stopBroadcast();
    }

    // Helper function to split a 65-byte signature into v, r, s
    function splitSignature(bytes memory sig) public pure returns (uint8 v, bytes32 r, bytes32 s) {
        require(sig.length == 65, "invalid signature length");
        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
    }
}