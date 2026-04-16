// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {console2} from "forge-std/console2.sol";

contract MyEIP712Contract is EIP712 {
    // Define the struct for the message
    struct Message {
        string message;
    }

    // Calculate the TYPEHASH for the Message struct
    // keccak256("Message(string message)")
    bytes32 public constant MESSAGE_TYPEHASH = 0xf30f2840588e47605f8476d894c1d95d7220f7eda638ebb2e21698e5013de90a; // Precompute this

    constructor(string memory name, string memory version) EIP712(name, version) {}

    function getMessageHash(string memory _message) public view returns (bytes32) {
        // Calculate hashStruct(message)
        bytes32 structHash = keccak256(abi.encode(
            MESSAGE_TYPEHASH,
            keccak256(bytes(_message)) // EIP-712 requires hashing string/bytes members
        ));
        
        // _hashTypedDataV4 constructs the final EIP-712 digest:
        // keccak256(abi.encodePacked(0x19, 0x01, domainSeparator, structHash))
        return _hashTypedDataV4(structHash);
    }

    function getSignerOZ(bytes32 digest, uint8 _v, bytes32 _r, bytes32 _s) public pure returns (address) {
        // Use ECDSA.tryRecover for safer signature recovery
        (address signer, ECDSA.RecoverError error, bytes32 errArg) = ECDSA.tryRecover(digest, _v, _r, _s);
        
        // Optional: Handle errors explicitly
        // require(error == ECDSA.RecoverError.NoError, "ECDSA: invalid signature");
        if (error != ECDSA.RecoverError.NoError) {
            // Handle specific errors or revert
            if (error == ECDSA.RecoverError.InvalidSignatureLength) revert("Invalid sig length");
            if (error == ECDSA.RecoverError.InvalidSignatureS) revert("Invalid S value");
            // ... etc. or a generic revert
            console2.logBytes32(errArg);
            revert("ECDSA: invalid signature");
        }
        
        return signer;
    }

    function verifySignerOZ(
        string memory _message,
        uint8 _v,
        bytes32 _r,
        bytes32 _s,
        address expectedSigner
    )
        public
        view
        returns (bool)
    {
        bytes32 digest = getMessageHash(_message);
        address actualSigner = getSignerOZ(digest, _v, _r, _s);
        require(actualSigner == expectedSigner, "Signer verification failed");
        require(actualSigner != address(0), "Invalid signer recovered"); // Additional check
        return true;
    }

    // Simple function to recover a signer's address
    function getSignerSimple(uint256 message, uint8 _v, bytes32 _r, bytes32 _s) public pure returns (address) {
        // Note: Hashing is simplified here for demonstration.
        // For a string, one would typically use keccak256(abi.encodePacked(string)).
        bytes32 hashedMessage = bytes32(message); 
        address signer = ecrecover(hashedMessage, _v, _r, _s);
        return signer;
    }
    
    // Simple function to verify if the recovered signer matches an expected signer
    function verifySignerSimple(
        uint256 message,
        uint8 _v,
        bytes32 _r,
        bytes32 _s,
        address signer // The expected signer's address
    )
        public
        pure
        returns (bool)
    {
        address actualSigner = getSignerSimple(message, _v, _r, _s);
        require(signer == actualSigner, "Signer verification failed"); // Check if recovered signer matches expected
        return true;
    }

    // EIP-191: The Signed Data Standard
    function getSigner191(uint256 message, uint8 _v, bytes32 _r, bytes32 _s) public view returns (address) {
        bytes1 prefix = bytes1(0x19);
        bytes1 eip191Version = bytes1(0x00); // Using version 0x00
        address intendedValidatorAddress = address(this); // Validator is this contract
        bytes32 applicationSpecificData = bytes32(message); // The message payload (simplified)
    
        // Construct the EIP-191 formatted message: 0x19 <1 byte version> <version specific data> <data to sign>
        bytes32 hashedMessage = keccak256(
            abi.encodePacked(prefix, eip191Version, intendedValidatorAddress, applicationSpecificData)
        );
    
        address signer = ecrecover(hashedMessage, _v, _r, _s);
        return signer;
    }

    // EIP-712: Typed Structured Data Hashing and Signing
    struct EIP712Domain {
        string  name;                // Name of the DApp or protocol
        string  version;             // Version of the signing domain (e.g., "1", "2")
        uint256 chainId;             // EIP-155 chain ID (e.g., 1 for Ethereum mainnet)
        address verifyingContract;   // Address of the contract that will verify the signature
        bytes32 salt;                // Optional unique salt for further domain separation
    }

    // 1. Define your message struct:
    // struct NumberMessage {
    //     uint256 number;
    // }
    // Or for a string message:
    // struct Message {
    //     string message;
    // }

    // 2. Calculate the `MESSAGE_TYPEHASH` (the `typeHash` for your message struct):
    // For uint256 number:
    // bytes32 public constant MESSAGE_TYPEHASH = keccak256(bytes("NumberMessage(uint256 number)"));
    // For string message:
    // bytes32 public constant MESSAGE_TYPEHASH = keccak256(bytes("Message(string message)"));

    // 3. Calculate `hashStruct(message)` (hash of the specific message instance):
    // Assume 'messageValue' is the uint256 value for the 'number' field
    // bytes32 hashedMessagePayload = keccak256(abi.encode(MESSAGE_TYPEHASH, messageValue));
    
    // For a struct instance NumberMessage myMessage = NumberMessage({number: messageValue});
    // bytes32 hashedMessagePayload = keccak256(abi.encode(MESSAGE_TYPEHASH, myMessage.number));
    // More generally, for a struct 'Mail { string from; string to; string contents; }'
    // MAIL_TYPEHASH = keccak256(bytes("Mail(string from,string to,string contents)"));
    // hashStructMail = keccak256(abi.encode(MAIL_TYPEHASH, mail.from, mail.to, mail.contents));

    // 4. Calculate `domainSeparator`: This is typically done once, often in the contract's constructor. It involves hashing an instance of the `EIP712Domain` struct.
    // Pseudo-code for domain separator calculation
    // EIP712DOMAIN_TYPEHASH = keccak256(bytes("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract,bytes32 salt)"));
    // domainSeparator = keccak256(abi.encode(
    //     EIP712DOMAIN_TYPEHASH,
    //     "MyDAppName",
    //     "1",
    //     block.chainid, // or a specific chainId
    //     address(this),
    //     MY_SALT // some bytes32 salt
    // ));

    // 5. Calculate the final `digest`:
    // bytes32 digest = keccak256(abi.encodePacked(
    //     bytes1(0x19),
    //     bytes1(0x01),
    //     domainSeparator, // Calculated in step 4
    //     hashedMessagePayload  // Calculated in step 3
    // ));

    // 6. Recover the signer:
    // address signer = ecrecover(digest, _v, _r, _s);
}