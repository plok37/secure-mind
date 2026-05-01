// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";

import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";

import {DeployAll} from "script/DeployAll.s.sol";
import {AnvilSetup} from "script/AnvilSetup.s.sol";

contract AnvilSetupTest is Test {
    DeployAll public deployer;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;
    SecureMindRobot public secureMindRobot;
    AnvilSetup public anvilSetup;

    address public USER = makeAddr("User");
    uint256 constant USER_BALANCE = 1 ether;

    function setUp() public {
        anvilSetup = new AnvilSetup();
    }

    function testAnvilSetup() public {
        anvilSetup.run();
        secureMindRobot = anvilSetup.mintAndListRobot().secureMindRobot();
        secureMindToken = anvilSetup.mintAndListRobot().secureMindToken();
        nftMarketplace = anvilSetup.mintAndListRobot().nftMarketplace();
        assertTrue(address(secureMindToken) != address(0), "SecureMindToken address should not be zero");
        assertTrue(address(nftMarketplace) != address(0), "NftMarketplace address should not be zero");
        assertTrue(address(secureMindRobot) != address(0), "SecureMindRobot address should not be zero");
        assert(secureMindRobot.mintStatus() == SecureMindRobot.MintStatus(1));
        assertEq(secureMindToken.balanceOf(anvilSetup.ANVIL_ACCOUNT_1()), 1 ether, "ANVIL_ACCOUNT_1 should have 1 SCM token");
        assertEq(secureMindRobot.getNumMinted(), 6, "6 robots should be minted");
    }
}


