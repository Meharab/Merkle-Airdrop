// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Script } from "forge-std/Script.sol";
import { console } from "forge-std/console.sol";

contract GenerateInput is Script {
    string constant FILE_PATH = "script/target/input.json";

    function run() external {
        // Define airdrop data
        string[] memory types = new string[](2);
        types[0] = "address";
        types[1] = "uint";

        uint256 amount = 2500 * 1e18; // Example amount

        address[] memory whitelist = new address[](4);
        whitelist[0] = 0x6CA6d1e2D5347Bfab1d91e883F1915560e09129D; // Genarated addresses from `makeAddrAndKey("testUser")`
        whitelist[1] = 0xAb5801a7D398351b8bE11C439e05C5B3259aeC9B;
        whitelist[2] = 0x1Db3439a222C519ab44bb1144fC28167b4Fa6EE6;
        whitelist[3] = 0xF57DE591496d9D0A5791523ff66698d955db9192;

        string memory json = createJSON(types, whitelist, amount);
        vm.writeFile(FILE_PATH, json);
        console.log("Successfully wrote input.json to %s", FILE_PATH);
    }

    function createJSON(
        string[] memory types,
        address[] memory whitelist,
        uint256 amount
    ) internal pure returns (string memory) {
        string memory json = "{";

        // Add types
        json = string.concat(json, "\"types\": [");
        for (uint i = 0; i < types.length; i++) {
            json = string.concat(json, "\"", types[i], "\"");
            if (i < types.length - 1) {
                json = string.concat(json, ", ");
            }
        }
        json = string.concat(json, "], ");

        // Add count
        json = string.concat(
            json,
            "\"count\": ",
            vm.toString(whitelist.length),
            ", "
        );

        // Add values
        json = string.concat(json, "\"values\": {");
        for (uint i = 0; i < whitelist.length; i++) {
            json = string.concat(
                json,
                "\"",
                vm.toString(i),
                "\": {",
                "\"0\": \"",
                vm.toString(whitelist[i]),
                "\", ",
                "\"1\": \"",
                vm.toString(amount),
                "\"}"
            );
            if (i < whitelist.length - 1) {
                json = string.concat(json, ", ");
            }
        }
        json = string.concat(json, "}}");
        return json;
    }
}