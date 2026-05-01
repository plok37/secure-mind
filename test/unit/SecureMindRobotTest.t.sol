// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Test} from "forge-std/Test.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";
import {DeployAll} from "script/DeployAll.s.sol";
import {console2} from "forge-std/console2.sol";

contract SecureMindRobotTest is Test {
    DeployAll public deployer;
    SecureMindToken public secureMindToken;
    SecureMindRobot public secureMindRobot;

    address public USER = makeAddr("User");
    uint256 constant USER_BALANCE = 1 ether;

    function setUp() public {
        deployer = new DeployAll();
        secureMindToken = deployer.deploySecureMindToken();
        secureMindRobot = deployer.deploySecureMindRobot(address(secureMindToken));
    }

    function testMintRobot() public {
        // Set up the user with enough SCM tokens to mint a robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(secureMindToken.balanceOf(USER), priceForOneRobot, "User should have enough SCM tokens");

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints a robot
        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(1));
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        assertEq(secureMindRobot.balanceOf(USER), 1, "User should own 1 robot");
        assertEq(secureMindRobot.getNumMinted(), 1, "User should have minted 1 robot");
    }

    function testValidTokenURI() public {
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(1));
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        string memory tokenURI = secureMindRobot.tokenURI(1);
        assertTrue(bytes(tokenURI).length > 0, "Token URI should not be empty");
    }

    function testInvalidTokenURI() public {
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(1));
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        vm.expectRevert();
        secureMindRobot.tokenURI(2);
    }

    function testTokensOfOwner() public {
        uint256 priceForTwoRobot = secureMindRobot.getPrice(2);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForTwoRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(2));
        secureMindRobot.publicMintRobot();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        uint256[] memory tokensIds = secureMindRobot.tokensOfOwner(USER);
        assertEq(tokensIds.length, 2, "User should have 1 token");
        assertEq(tokensIds[0], 1, "Token ID should be 1");
        assertEq(tokensIds[1], 2, "Token ID should be 2");
    }

    function testNumberOfTokensMintedByUser() public {
        uint256 priceForThreeRobot = secureMindRobot.getPrice(3);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForThreeRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(3));
        secureMindRobot.publicMintRobot();
        secureMindRobot.publicMintRobot();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        uint256 numberMinted = secureMindRobot.numberMinted(USER);
        assertEq(numberMinted, 3, "User should have minted 3 robots");
    }

    function testSetPricing() public {
        uint256[] memory newMintPricing = new uint256[](4);
        newMintPricing[0] = 0.1 ether;
        newMintPricing[1] = 0.2 ether;
        newMintPricing[2] = 0.3 ether;
        newMintPricing[3] = 0.4 ether;

        uint256[] memory newSupplyLimit = new uint256[](4);
        newSupplyLimit[0] = 0;
        newSupplyLimit[1] = 300;
        newSupplyLimit[2] = 500;
        newSupplyLimit[3] = 700;

        vm.prank(address(deployer));
        secureMindRobot.setPricing(newSupplyLimit, newMintPricing);

        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        assertEq(priceForOneRobot, 0.1 ether, "Price for one robot should be updated");
    }

    function testsetTokenMaxPerWallet() public {
        uint256 newMaxTokens = 10;
        vm.prank(address(deployer));
        secureMindRobot.setTokenMaxPerWallet(newMaxTokens);

        uint256 maxTokens = secureMindRobot.maxTokensOwnableInWallet();
        assertEq(maxTokens, newMaxTokens, "Max tokens per wallet should be updated");
    }

    function testsetMaxTokenSupply() public {
        uint256 newMaxTokenSupply = 2000;
        vm.prank(address(deployer));
        secureMindRobot.setMaxTokenSupply(newMaxTokenSupply);

        uint256 maxTokenSupply = secureMindRobot.MAX_TOKEN_SUPPLY();
        assertEq(maxTokenSupply, newMaxTokenSupply, "Max token supply should be updated");
    }

    function testsetContractRenderer() public {
        address newRenderer = makeAddr("NewRenderer");
        vm.prank(address(deployer));
        secureMindRobot.setContractRenderer(newRenderer);

        address currentRenderer = address(secureMindRobot.contractRenderer());
        assertEq(currentRenderer, newRenderer, "Contract renderer should be updated");
    }

    function testwithdrawSCMTokens() public {
        uint256 priceForTwoRobot = secureMindRobot.getPrice(2);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForTwoRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(2));
        secureMindRobot.publicMintRobot();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();

        uint256 initialBalance = secureMindToken.balanceOf(address(deployer));
        vm.prank(address(deployer));
        secureMindRobot.withdrawSCMTokens(address(deployer));
        uint256 finalBalance = secureMindToken.balanceOf(address(deployer));

        assertEq(finalBalance, initialBalance + priceForTwoRobot, "Deployer should receive the SCM tokens");
    }

    function testDirectSendingEth() public {
        vm.prank(address(deployer));
        vm.expectRevert(SecureMindRobot.DirectPaymentsNotAllowed.selector);
        (bool success,) = address(secureMindRobot).call{value: 1 ether}("");
        assertEq(success, false);
    }

    function testMintRobotWhenMintStatusClosed() public {
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(2));
        vm.expectRevert();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();
    }

    function testMintMoreThanMaxTokenSupply() public {
        uint256 newMaxTokenSupply = 10;
        vm.prank(address(deployer));
        secureMindRobot.setMaxTokenSupply(newMaxTokenSupply);

        uint256 maxTokenSupply = secureMindRobot.MAX_TOKEN_SUPPLY();
        assertEq(maxTokenSupply, newMaxTokenSupply, "Max token supply should be updated");

        uint256 priceForOneRobot = secureMindRobot.getPrice(11);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(11));
        for (uint i = 0; i < 10; i++) {
            secureMindRobot.publicMintRobot();
        }
        vm.expectRevert(SecureMindRobot.Overcap.selector);
        secureMindRobot.publicMintRobot();
    }

    function testMintMoreThanOwnableRobotsInWallet() public {
        uint256 newMaxTokens = 10;
        vm.prank(address(deployer));
        secureMindRobot.setTokenMaxPerWallet(newMaxTokens);

        uint256 maxTokens = secureMindRobot.maxTokensOwnableInWallet();
        assertEq(maxTokens, newMaxTokens, "Max tokens per wallet should be updated");

        uint256 priceForOneRobot = secureMindRobot.getPrice(11);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);

        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(11));
        for (uint i = 0; i < 10; i++) {
            secureMindRobot.publicMintRobot();
        }
        vm.expectRevert();
        secureMindRobot.publicMintRobot();
    }

    function testMintRobotWithInsufficientAllowance() public {
        uint256 priceForTwoRobot = secureMindRobot.getPrice(2);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForTwoRobot);
        assertEq(secureMindToken.balanceOf(USER), priceForTwoRobot, "User should have enough SCM tokens");

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        vm.startPrank(USER);
        // Only approve allowance for minting one robot
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(1));
        secureMindRobot.publicMintRobot();

        // The second robot minting will revert as allowance are not enough
        vm.expectRevert();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();
    }

    function testMintRobotWithInsufficientSCMTokens() public {
        // Only give amount of $SCM for minting one robot
        uint256 priceForOneRobot = secureMindRobot.getPrice(1);
        vm.prank(address(deployer));
        secureMindToken.mint(USER, priceForOneRobot);
        assertEq(secureMindToken.balanceOf(USER), priceForOneRobot, "User should have enough SCM tokens");

        // Set the mint status to public
        vm.prank(address(deployer));
        secureMindRobot.setMintStatus(1);

        // User mints the first robot
        vm.startPrank(USER);
        secureMindToken.approve(address(secureMindRobot), secureMindRobot.getPrice(2));
        secureMindRobot.publicMintRobot();

        // User try to mint the second robot with insufficient amount of $SCM
        vm.expectRevert();
        secureMindRobot.publicMintRobot();
        vm.stopPrank();
    }

    function testSetPricingWithWrongFormat() public {
        uint256[] memory newMintPricing = new uint256[](3);
        newMintPricing[0] = 0.1 ether;
        newMintPricing[1] = 0.2 ether;
        newMintPricing[2] = 0.3 ether;

        uint256[] memory newSupplyLimit = new uint256[](4);
        newSupplyLimit[0] = 0;
        newSupplyLimit[1] = 300;
        newSupplyLimit[2] = 500;
        newSupplyLimit[3] = 700;

        vm.prank(address(deployer));
        vm.expectRevert();
        secureMindRobot.setPricing(newSupplyLimit, newMintPricing);
    }
}