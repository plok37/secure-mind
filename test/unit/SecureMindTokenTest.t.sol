// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";
import {DeployAll} from "script/DeployAll.s.sol";
import {console2} from "forge-std/console2.sol";

contract SecureMindTokenTest is Test {
    DeployAll public deployer;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;

    address public USER = makeAddr("User");

    function setUp() public {
        deployer = new DeployAll();
        secureMindToken = deployer.deploySecureMindToken();
    }

    function testMintAsOwner() public {
        vm.prank(address(deployer));
        secureMindToken.mint(USER, 1 ether);
        assertEq(secureMindToken.balanceOf(USER), 1 ether, "User should have 1 SCM token");
    }

    function testMintAsNotOwner() public {
        vm.prank(USER);
        vm.expectRevert(SecureMindToken.NotOwner.selector);
        secureMindToken.mint(address(deployer), 1 ether);
    }

    function testRewardValidSlug() public {
        string memory validSlug = "starter";
        vm.prank(USER);
        bool success = secureMindToken.reward(USER, validSlug);
        assertTrue(success, "Reward should be successful for valid slug");
        assertEq(secureMindToken.balanceOf(USER), 1 ether, "User should have 1 SCM token after reward");
    }

    function testRewardInvalidSlug() public {
        string memory invalidSlug = "invalid-slug";
        vm.prank(USER);
        bool success = secureMindToken.reward(USER, invalidSlug);
        assertFalse(success, "Reward should fail for invalid slug");
        assertEq(secureMindToken.balanceOf(USER), 0, "User should not receive SCM token for invalid slug");
    }

    function testRewardSecondClaim() public {
        string memory validSlug = "starter";
        vm.prank(USER);
        secureMindToken.reward(USER, validSlug);
        vm.prank(USER);
        bool success = secureMindToken.reward(USER, validSlug);
        assertFalse(success, "Reward should fail if already claimed");
        assertEq(secureMindToken.balanceOf(USER), 1 ether, "User should still have 1 SCM token after second claim");
    }
}