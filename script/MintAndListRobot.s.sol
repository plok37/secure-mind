// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {SecureMindRobot} from "src/SecureMindRobot.sol";
import {SecureMindToken} from "src/SecureMindToken.sol";
import {NftMarketplace} from "src/NftMarketplace.sol";
import {console2} from "forge-std/console2.sol";

contract MintAndListRobot is Script {
    SecureMindRobot public secureMindRobot;
    SecureMindToken public secureMindToken;
    NftMarketplace public nftMarketplace;

    constructor(SecureMindRobot _secureMindRobot, SecureMindToken _secureMindToken, NftMarketplace _nftMarketplace) {
        secureMindRobot = SecureMindRobot(_secureMindRobot);
        secureMindToken = SecureMindToken(_secureMindToken);
        nftMarketplace = NftMarketplace(_nftMarketplace);
    }

    function run() external {
        vm.startBroadcast();
        mintAndListRobot(secureMindToken, secureMindRobot, nftMarketplace);
        vm.stopBroadcast();
    }

    function mintAndListRobot(
        SecureMindToken _secureMindToken,
        SecureMindRobot _secureMindRobot,
        NftMarketplace _nftMarketplace
    ) private {
        // Approve allowance for $SCM to the SecureMindRobot for minting
        _secureMindToken.approve(
            address(_secureMindRobot),
            _secureMindRobot.getPrice(1)
        );

        // Mint a robot
        uint256 tokenId = _secureMindRobot.publicMintRobot();
        console2.log("Minted Robot with tokenId:", tokenId);
        
        _secureMindRobot.approve(address(_nftMarketplace), tokenId);
        _nftMarketplace.listItem(
            address(_secureMindRobot),
            tokenId,
            _secureMindRobot.getPrice(1)
        );
    }
}
