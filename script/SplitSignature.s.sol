// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Script, console } from "forge-std/Script.sol";

contract SplitSignature is Script {
    error SplitSignatureScript_InvalidSignatureLength();

    function splitSignature(bytes memory sig)
        internal
        pure
        returns (uint8 v, bytes32 r, bytes32 s)
    {
        // Signatures are 65 bytes long (32 bytes for r, 32 bytes for s, 1 byte for v)
        if (sig.length != 65) {
            revert SplitSignatureScript_InvalidSignatureLength();
        }
        assembly {
            r := mload(add(sig, 32)) // First 32 bytes from the start of sig data
            s := mload(add(sig, 64)) // Next 32 bytes
            v := byte(0, mload(add(sig, 96))) // Final byte (the 65th byte)
        }
    }

    function run() external {
        // Read the cleaned signature from the temporary file
        string memory sigString = vm.readFile("signature.txt");
        bytes memory sigBytes = vm.parseBytes(sigString); // Convert hex string to bytes

        (uint8 v, bytes32 r, bytes32 s) = splitSignature(sigBytes);

        // Log v, r, and s to standard output for the bash script to capture
        console.log("v value:");
        console.log(v);
        console.log("r value:");
        console.logBytes32(r);
        console.log("s value:");
        console.logBytes32(s);
    }
}