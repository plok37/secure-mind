// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {DeployAll} from "script/DeployAll.s.sol";
import {MintAndListRobot} from "script/MintAndListRobot.s.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";

contract AnvilSetup is Script {
    DeployAll public deployer;
    MintAndListRobot public mintAndListRobot;
    address public constant ANVIL_ACCOUNT_1 = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;

    function run() external {
        deployer = new DeployAll();

        (
            SecureMindRobot secureMindRobot,
            SecureMindToken secureMindToken,
            NftMarketplace nftMarketplace
        ) = deployer.run();

        mintAndListRobot = new MintAndListRobot(
            secureMindRobot,
            secureMindToken,
            nftMarketplace
        );

        console2.log("SecureMindToken deployed at:", address(secureMindToken));
        console2.log("SecureMindRobot deployed at:", address(secureMindRobot));
        console2.log("NftMarketplace deployed at:", address(nftMarketplace));

        vm.startBroadcast();
        secureMindRobot.setMintStatus(1);

        // Mint 1 SCM token to ANVIL_ACCOUNT_1
        secureMindToken.mint(ANVIL_ACCOUNT_1, 1 ether);
        vm.stopBroadcast();

        // Mint and list 6 robots
        for (uint256 i = 0; i < 6; i++) {
            mintAndListRobot.run();
        }
    }
}