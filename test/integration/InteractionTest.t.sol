// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";

import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";

import {DeployAll} from "script/DeployAll.s.sol";
import {MintAndListRobot} from "script/MintAndListRobot.s.sol";

contract InteractionTest is Test {
    DeployAll public deployer;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;
    SecureMindRobot public secureMindRobot;
    MintAndListRobot public mintAndListRobot;

    address public USER = makeAddr("User");
    uint256 constant USER_BALANCE = 1 ether;

    function setUp() public {
        deployer = new DeployAll();
        (
            address _secureMindRobot,
            address _secureMindToken,
            address _nftMarketplace
        ) = deployer.deployAllContracts();
        
        secureMindToken = SecureMindToken(_secureMindToken);
        nftMarketplace = NftMarketplace(_nftMarketplace);
        secureMindRobot = SecureMindRobot(payable(_secureMindRobot));

        mintAndListRobot = new MintAndListRobot(
            secureMindRobot,
            secureMindToken,
            nftMarketplace
        );
    }

    function testMintAndListRobot() public {      

        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(msg.sender, priceForOneRobot);
        assertEq(secureMindToken.balanceOf(msg.sender), priceForOneRobot, "User should have enough SCM tokens");

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);
    
        uint256 initialNftBalance = secureMindRobot.balanceOf(msg.sender);
        uint256 mintPrice = secureMindRobot.getPrice(1);

        mintAndListRobot.run();
        
        // Check that a robot was minted to the user
        assertEq(secureMindRobot.balanceOf(msg.sender), initialNftBalance + 1, "Robot was not minted");
        
        // Get the token ID of the minted robot
        uint256[] memory tokensOwned = secureMindRobot.tokensOfOwner(msg.sender);
        uint256 tokenId = tokensOwned[tokensOwned.length - 1];
        
        // Check that the robot was successfully listed on the marketplace
        NftMarketplace.Listing memory listing = nftMarketplace.getListing(address(secureMindRobot), tokenId);
            
        assertEq(listing.seller, msg.sender, "Seller is incorrect");
        assertEq(listing.price, mintPrice, "Listing price is incorrect");
        assertTrue(listing.price > 0, "Listing is not active");
        
        // Check that the user's SCM token balance decreased by the mint price
        assertEq(secureMindToken.balanceOf(msg.sender), 0, "SCM token balance not decreased correctly");
    }
}
