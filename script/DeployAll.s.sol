// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";

import {console} from "forge-std/console.sol";

contract DeployAll is Script {
    SecureMindRobot public secureMindRobot;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;

    function run() external returns (SecureMindRobot, SecureMindToken, NftMarketplace) {
        vm.startBroadcast();

        (address _secureMindRobot, address _secureMindToken, address _nftMarketplace) = deployAllContracts();
        secureMindRobot = SecureMindRobot(payable(_secureMindRobot));
        secureMindToken = SecureMindToken(_secureMindToken);
        nftMarketplace = NftMarketplace(_nftMarketplace);

        vm.stopBroadcast();

        return (secureMindRobot, secureMindToken, nftMarketplace);
    }

    function deployAllContracts() public returns (address, address, address) {
        secureMindToken = new SecureMindToken();
        secureMindRobot = new SecureMindRobot(address(secureMindToken));
        nftMarketplace = new NftMarketplace(address(secureMindToken));

        return (address(secureMindRobot), address(secureMindToken), address(nftMarketplace));
    }

    function deploySecureMindRobot(address _secureMindToken) public returns (SecureMindRobot) {
        secureMindRobot = new SecureMindRobot(address(_secureMindToken));
        return secureMindRobot;
    }

    function deploySecureMindToken() public returns (SecureMindToken) {
        secureMindToken = new SecureMindToken();
        return secureMindToken;
    }

    function deployNftMarketplace(address _secureMindToken) public returns (NftMarketplace) {
        nftMarketplace = new NftMarketplace(address(_secureMindToken));
        return nftMarketplace;
    }
}
