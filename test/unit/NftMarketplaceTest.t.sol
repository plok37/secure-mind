// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";
import {DeployAll} from "script/DeployAll.s.sol";
import {console2} from "forge-std/console2.sol";

contract NftMarketplaceTest is Test {
    DeployAll public deployer;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;
    SecureMindRobot public secureMindRobot;

    address public USER = makeAddr("User");
    uint256 constant USER_BALANCE = 1 ether;

    function setUp() public {
        deployer = new DeployAll();
        secureMindToken = deployer.deploySecureMindToken();
        nftMarketplace = deployer.deployNftMarketplace(
            address(secureMindToken)
        );
        secureMindRobot = deployer.deploySecureMindRobot(
            address(secureMindToken)
        );
    }

    function testListItem() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );
    }

    function testCancelListing() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );

        nftMarketplace.cancelListing(address(secureMindRobot), 1);
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            address(0),
            "The listing should be cancelled"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            0,
            "The price should be reset to 0"
        );
        vm.stopPrank();
    }

    function testBuyItem() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );

        address buyer = makeAddr("Buyer");
        vm.prank(address(deployer));
        secureMindToken.mint(buyer, 1 ether);

        vm.startPrank(buyer);
        secureMindToken.approve(address(nftMarketplace), 1 ether);
        nftMarketplace.buyItem(address(secureMindRobot), 1);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            address(0),
            "The listing should be removed after purchase"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            0,
            "The price should be reset to 0"
        );
        assertEq(
            secureMindRobot.ownerOf(1),
            buyer,
            "The buyer should be the new owner of the robot"
        );
    }

    function testwithdrawProceeds() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );

        address buyer = makeAddr("Buyer");
        vm.prank(address(deployer));
        secureMindToken.mint(buyer, 1 ether);

        vm.startPrank(buyer);
        secureMindToken.approve(address(nftMarketplace), 1 ether);
        nftMarketplace.buyItem(address(secureMindRobot), 1);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            address(0),
            "The listing should be removed after purchase"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            0,
            "The price should be reset to 0"
        );
        assertEq(
            secureMindRobot.ownerOf(1),
            buyer,
            "The buyer should be the new owner of the robot"
        );

        // Withdraw proceeds
        uint256 proceedsBefore = secureMindToken.balanceOf(USER);
        vm.prank(USER);
        nftMarketplace.withdrawProceeds();
        uint256 proceedsAfter = secureMindToken.balanceOf(USER);
        assertEq(
            proceedsAfter,
            proceedsBefore + 1 ether,
            "The user should have received the proceeds from the sale"
        );
    }

    function testUpdateListing() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );

        // Update the listing price
        vm.prank(USER);
        nftMarketplace.updateListing(address(secureMindRobot), 1, 2 ether);

        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should still be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            2 ether,
            "The price should be updated to 2 ether"
        );
    }

    function testRevertListingListedItem() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.expectRevert(
            abi.encodeWithSelector(
                NftMarketplace.AlreadyListed.selector,
                address(secureMindRobot),
                1
            )
        );
        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
    }

    function testRevertBuyingUnlistedItem() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);
        vm.stopPrank();

        address BUYER = makeAddr("Buyer");
        vm.prank(address(deployer));
        secureMindToken.mint(BUYER, 1 ether);
        assertEq(
            secureMindToken.balanceOf(BUYER),
            1 ether,
            "Buyer should have enough SCM tokens"
        );

        vm.prank(BUYER);
        vm.expectRevert(
            abi.encodeWithSelector(
                NftMarketplace.NotListed.selector,
                address(secureMindRobot),
                1
            )
        );
        nftMarketplace.buyItem(address(secureMindRobot), 1);
    }

    function testGetProceeds() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);

        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            USER,
            "The seller should be the user"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            1 ether,
            "The price should be set to 1 ether"
        );

        address buyer = makeAddr("Buyer");
        vm.prank(address(deployer));
        secureMindToken.mint(buyer, 1 ether);

        vm.startPrank(buyer);
        secureMindToken.approve(address(nftMarketplace), 1 ether);
        nftMarketplace.buyItem(address(secureMindRobot), 1);
        vm.stopPrank();
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).seller,
            address(0),
            "The listing should be removed after purchase"
        );
        assertEq(
            nftMarketplace.getListing(address(secureMindRobot), 1).price,
            0,
            "The price should be reset to 0"
        );
        assertEq(
            secureMindRobot.ownerOf(1),
            buyer,
            "The buyer should be the new owner of the robot"
        );

        uint256 proceeds = nftMarketplace.getProceeds(USER);
        vm.prank(USER);
        assertEq(
            proceeds,
            1 ether,
            "The proceeds should be equal to the sale price of the robot"
        );
    }

    function testGetPaymentToken() public view {
        address paymentToken = nftMarketplace.getPaymentToken();
        assertEq(
            paymentToken,
            address(secureMindToken),
            "The payment token should be the SecureMindToken address"
        );
    }

    function testRevertNotOwner() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        secureMindRobot.approve(address(nftMarketplace), 1);
        vm.stopPrank();

        address notOwner = makeAddr("NotOwner");
        vm.prank(notOwner);
        vm.expectRevert(NftMarketplace.NotOwner.selector);
        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
    }

    function testRevertNotApprovedForMarketplace() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot
        address approveOtherContract = makeAddr("ApproveOtherContract");
        secureMindRobot.approve(approveOtherContract, 1);
        vm.expectRevert(NftMarketplace.NotApprovedForMarketplace.selector);
        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();
    }

    function testRevertNoProceeds() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot and list it
        secureMindRobot.approve(address(nftMarketplace), 1);
        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.stopPrank();

        vm.prank(USER);
        vm.expectRevert(NftMarketplace.NoProceeds.selector);
        nftMarketplace.withdrawProceeds();
    }

    function testRevertPriceMustBeAboveZeroWhenListing() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot and list it
        secureMindRobot.approve(address(nftMarketplace), 1);
        vm.expectRevert(NftMarketplace.PriceMustBeAboveZero.selector);
        nftMarketplace.listItem(address(secureMindRobot), 1, 0);
        vm.stopPrank();
    }

    function testRevertPriceMustBeAboveZeroWhenUpdateListing() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(
            secureMindToken.balanceOf(USER),
            priceForOneRobot,
            "User should have enough SCM tokens"
        );

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(
            address(secureMindRobot),
            secureMindRobot.getPrice(1)
        );
        secureMindRobot.publicMintRobot();

        // Approve the NFT marketplace to handle the robot and list it
        secureMindRobot.approve(address(nftMarketplace), 1);
        nftMarketplace.listItem(address(secureMindRobot), 1, 1 ether);
        vm.expectRevert(NftMarketplace.PriceMustBeAboveZero.selector);
        nftMarketplace.updateListing(address(secureMindRobot), 1, 0);
        vm.stopPrank();
    }
}
