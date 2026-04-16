// script/Interact.s.sol
pragma solidity ^0.8.24; // Or your compatible version

import { Script } from "forge-std/Script.sol";
import { DevOpsTools } from "foundry-devops/src/DevOpsTools.sol"; // Utility for deployment lookups
import { MerkleAirdrop } from "../src/MerkleAirdrop.sol"; // Path to your MerkleAirdrop contract

contract ClaimAirdrop is Script {
    // Constants for the claim
    address CLAIMING_ADDRESS = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; // Anvil's first default account
    uint256 CLAIMING_AMOUNT = 25 * 1e18; // 25 tokens, assuming 18 decimals
    bytes32 PROOF_ONE = 0xd14d5c931158119d0449ffcac3d47d028c8c359d34d664d95962b3b056ad; // Example Merkle proof element
    bytes32 PROOF_TWO = 0x5e5d0d1edb5478944ecab36d95a94c3bbdd218d75f624caa71d87896b57b; // Example Merkle proof element
    bytes32[] proof = [PROOF_ONE, PROOF_TWO];
    // Signature from CLAIMING_ADDRESS authorizing this claim
    bytes private SIGNATURE = hex"fbd2278ebf23fb5fe9248480c8f4be8a4e9b07f7c3ad01333c8d5b5dec511602a2a06c24085d807c838ba"; // Example signature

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