// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract SecureMindToken is ERC20 {
    error NotOwner();

    address public owner;
    mapping(address account => mapping(string slug => bool hasClaimed))
        public hasClaimedReward;
    string[21] validSlugs = [
        "starter",
        "exploit-contract",
        "exploit-script",
        "overflow-underflow",
        "denial-of-service",
        "hash-collision",
        "price-oracle-manipulation",
        "reentrancy",
        "block-timestamp-manipulation",
        "delegatecall-injection",
        "insecure-randomness",
        "nft-reentrancy",
        "access-control",
        "storage-collision",
        "inline-assembly",
        "front-running",
        "flash-loan",
        "thunder-loan",
        "voting-platform",
        "dating-dapp",
        "securemind-university"
    ];

    constructor() ERC20("SecureMind", "SCM") {
        owner = msg.sender;
        _mint(msg.sender, 1000000 * 10 ** decimals());
    }

    function mint(address to, uint256 amount) external {
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _mint(to, amount);
    }

    function reward(address to, string memory slug) external returns (bool) {
        bool isValidSlug = false;
        for (uint256 i = 0; i < validSlugs.length; i++) {
            if (
                keccak256(abi.encodePacked(slug)) ==
                keccak256(abi.encodePacked(validSlugs[i]))
            ) {
                isValidSlug = true;
                break;
            }
        }
        if (!isValidSlug || hasClaimedReward[to][slug] == true) {
            return false;
        }
        hasClaimedReward[to][slug] = true;
        _mint(to, 1 * 10 ** decimals());
        return true;
    }
}
