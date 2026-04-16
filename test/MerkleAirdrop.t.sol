// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Test, console } from "forge-std/Test.sol";
import { MerkleAirdrop } from "../src/MerkleAirdrop.sol";
import { BagelToken } from "../src/BagelToken.sol";
import { ZkSyncChainChecker } from "lib/foundry-devops/src/ZkSyncChainChecker.sol"; // If using foundry-devops
import { DeployMerkleAirdrop } from "../../script/DeployMerkleAirdrop.s.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol"; // Assuming IERC20 is already imported

contract MerkleAirdropTest is Test, ZkSyncChainChecker {
    MerkleAirdrop public airdrop;
    BagelToken public token;
    
    // This ROOT value is derived from your Merkle tree generation script
    // It will be updated later in the process
    bytes32 public ROOT = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    uint256 public AMOUNT_TO_CLAIM = 25 * 1e18; // Example claim amount for the test user
    uint256 public AMOUNT_TO_SEND; // Total tokens to fund the airdrop contract
    
    // User-specific data
    address user;
    uint256 userPrivKey; // Private key for the test user
    address public gasPayer; // The new address for the gas payer
    
    // Merkle Proof for the test user
    // The structure (e.g., bytes32[2]) depends on your Merkle tree's depth
    // These specific values will be populated from your Merkle tree output
    bytes32 proofOne = 0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a;
    bytes32 proofTwo = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;
    bytes32[] public PROOF = [proofOne, proofTwo];

    function setUp() public {
        if (!isZkSyncChain()) { // This check is from ZkSyncChainChecker
            // Deploy with the script
            DeployMerkleAirdrop deployer = new DeployMerkleAirdrop();
            (airdrop, token) = deployer.deployMerkleAirdrop();
        } else {
            // 1. Deploy the ERC20 Token
            token = new BagelToken();
        
            // 3. Deploy the MerkleAirdrop Contract
            // Pass the Merkle ROOT and the address of the token contract.
            airdrop = new MerkleAirdrop(ROOT, token);
        
            // 4. Fund the Airdrop Contract (Critical Step!)
            // The airdrop contract needs tokens to distribute.
            // Let's assume our test airdrop is for 4 users, each claiming AMOUNT_TO_CLAIM.
            AMOUNT_TO_SEND = AMOUNT_TO_CLAIM * 4;
        
            // The test contract itself is the owner of the BagelToken by default upon deployment.
            address owner = address(this); // or token.owner() if explicitly set elsewhere
        
            // Mint tokens to the owner (the test contract).
            token.mint(owner, AMOUNT_TO_SEND);
        
            // Transfer the minted tokens to the airdrop contract.
            // Note the explicit cast of `airdrop` (contract instance) to `address`.
            token.transfer(address(airdrop), AMOUNT_TO_SEND);
        }
        // 2. Generate a Deterministic Test User
        // `makeAddrAndKey` creates a predictable address and private key.
        // This is crucial because we need to know the user's address *before*
        // generating the Merkle tree that includes them.
        (user, userPrivKey) = makeAddrAndKey("user");
        gasPayer = makeAddr("gasPayer"); // Create gasPayer address
    }

    function testUsersCanClaim() public {
        console.log("User address", user);
        // 0. Get the user's starting token balance
        uint256 startingBalance = token.balanceOf(user);

        // 1. Get the message digest that the user needs to sign
        // This calls the getMessageHash function from the MerkleAirdrop contract
        bytes32 digest = airdrop.getMessageHash(user, AMOUNT_TO_CLAIM);
    
        // 2. User signs the digest using their private key
        // vm.sign is a Foundry cheatcode
        uint8 v;
        bytes32 r;
        bytes32 s;
        (v, r, s) = vm.sign(userPrivKey, digest);
    
        // 3. For debugging, log the signature components:
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(user, AMOUNT_TO_CLAIM))));
        console.logBytes32(leaf); // Debug: Log the calculated leaf hash for the test user
    
        // 4. Simulate the claim transaction from the user's address
        // `vm.prank(address)` sets `msg.sender` for the *next* external call only.
        // The gasPayer calls the claim function with the user's signature
        vm.prank(gasPayer); // Set the next msg.sender to be gasPayer
    
        // 5. Call the claim function on the airdrop contract
        airdrop.claim(user, AMOUNT_TO_CLAIM, PROOF, v, r, s);
    
        // 6. Get the user's ending token balance
        uint256 endingBalance = token.balanceOf(user);
    
        // For debugging, you can log the ending balance:
        console.log("User's Ending Balance: ", endingBalance);
    
        // 7. Assert that the balance increased by the expected claim amount
        assertEq(endingBalance - startingBalance, AMOUNT_TO_CLAIM, "User did not receive the correct amount of tokens");
    }
}