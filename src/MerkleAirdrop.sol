// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { IERC20, SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { MerkleProof } from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import { EIP712 } from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import { ECDSA } from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract MerkleAirdrop is EIP712 {
    // Purpose:
    // 1. Manage a list of addresses and corresponding token amounts eligible for the airdrop.
    // 2. Provide a mechanism for eligible users to claim their allocated tokens.

    // Errors
    error MerkleAirdrop_InvalidProof();
    error MerkleAirdrop_AlreadyClaimed(); // Added error for clarity
    error MerkleAirdrop_InvalidSignature();

    using SafeERC20 for IERC20;

    // State Variables
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;
    mapping(address claimant => bool) private s_hasClaimed; // Tracks claimed addresses
    // EIP-712 Typehash for our specific claim structure
    // "AirdropClaim(address account,uint256 amount)"
    bytes32 private constant MESSAGE_TYPEHASH = 0x810786b83997ad50983567660c1d9050f79500bb7c2470579e75690d45184163;
    // It's good practice to pre-compute this hash: keccak256("AirdropClaim(address account,uint256 amount)")

    // The struct representing the data to be signed
    struct AirdropClaim {
        address account;
        uint256 amount;
    }

    // Events
    event Claim(address indexed account, uint256 amount);

    constructor(bytes32 merkleRoot, IERC20 airdropToken) EIP712("MerkleAirdrop", "1") { // Initialize EIP712 with contract name and version 
        i_merkleRoot = merkleRoot;
        i_airdropToken = airdropToken;
    }

    function claim(
        address account,          // The recipient/signer address
        uint256 amount,           // The amount being claimed
        bytes32[] calldata merkleProof, // Merkle proof for the claim
        uint8 v,                  // Signature recovery ID
        bytes32 r,                // Signature component r
        bytes32 s                 // Signature component s
    ) external {
        // CHECK 1: Has this account already claimed?
        if (s_hasClaimed[account]) {
            revert MerkleAirdrop_AlreadyClaimed();
        }

        // --- New Signature Check ---
        // Construct the digest the user should have signed
        bytes32 digest = getMessage(account, amount);
        // Verify the signature
        if (!_isValidSignature(account, digest, v, r, s)) {
            revert MerkleAirdrop_InvalidSignature();
        }
        // --- End of Signature Check ---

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

    // Function to compute the EIP-712 digest
    function getMessage(address account, uint256 amount) public view returns (bytes32) {
        // 1. Hash the struct instance according to EIP-712 struct hashing rules
        bytes32 structHash = keccak256(abi.encode(
            MESSAGE_TYPEHASH,
            AirdropClaim({account: account, amount: amount}) // Encode struct explicitly
        ));

        // 2. Combine with domain separator using _hashTypedDataV4 from EIP712 contract
        // _hashTypedDataV4 constructs the EIP-712 digest:
        // keccak256(abi.encodePacked("\x19\x01", _domainSeparatorV4(), structHash))
        return _hashTypedDataV4(structHash);
    }

    // Add this internal function to your contract
    function _isValidSignature(
        address expectedSigner, // The address we expect to have signed (claim.account)
        bytes32 digest,         // The EIP-712 digest calculated by getMessage
        uint8 v,
        bytes32 r,
        bytes32 s
    ) internal pure returns (bool) {
        // Attempt to recover the signer address from the digest and signature components
        // ECDSA.tryRecover is preferred as it handles signature malleability and
        // returns address(0) on failure instead of reverting.
        (address actualSigner,,) = ECDSA.tryRecover(digest, v, r, s);
    
        // Check two things:
        // 1. Recovery was successful (actualSigner is not the zero address).
        // 2. The recovered signer matches the expected signer (the 'account' parameter).
        return actualSigner != address(0) && actualSigner == expectedSigner;
    }

    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }

    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    }
}