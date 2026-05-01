// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {ERC721A} from "@ERC721A/contracts/ERC721A.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {Base64} from '@openzeppelin/contracts/utils/Base64.sol';

import {IRobotRenderer} from "src/IRobotRenderer.sol";
import {RobotRenderer} from "src/RobotRenderer.sol";

import {SecureMindToken} from "src/SecureMindToken.sol";

/// @title SecureMind Robot
/// @author @plok7337
/// @notice SecureMind Robot is a 100% fully on-chain robot NFT collection specifically designed for the SecureMind.
contract SecureMindRobot is RobotRenderer, ERC721A, Ownable {

    error DirectPaymentsNotAllowed();
    error PaymentFailed();    
    error InsufficientSCMTokenToPay();
    error InsufficientSCMTokenAllowance();
    error Overcap();

    uint256 public MAX_TOKEN_SUPPLY = 1000;

    // 3 pricing tiers
    uint256[] public mintSupplyLimits = [0, 250, 500, 750];
    uint256[] public mintPricing = [0.005 ether, 0.01 ether, 0.015 ether, 0.02 ether];

    enum MintStatus {
        CLOSED, // 0
        PUBLIC // 1
    }

    // mint pricing
    MintStatus public mintStatus = MintStatus.CLOSED;
    uint256 public maxTokensOwnableInWallet = 25;

    // character data
    mapping(uint256 => uint256) public seeds;

    // contracts
    IRobotRenderer public contractRenderer;
    SecureMindToken public secureMindToken;

    constructor(address _secureMindToken) ERC721A("SecureMind Robot", "SCMRobot") Ownable(_msgSender()) {
        contractRenderer = IRobotRenderer(this);
        secureMindToken = SecureMindToken(_secureMindToken);
    }

    modifier verifyTokenId(uint256 tokenId) {
        require(tokenId >= _startTokenId() && tokenId <= _totalMinted(), "Invalid tokenId");
        _;
    }

    modifier verifySupply(uint256 numToMint) {
        require(numToMint > 0, "Mint one at least");
        require(_totalMinted() + numToMint <= MAX_TOKEN_SUPPLY, Overcap());

        _;
    }    
    
    // randomize seed
    function _saveNewRandomSeed(uint256 tokenId) private {
        seeds[tokenId] = uint256(keccak256(abi.encodePacked(blockhash(block.number + 1), tokenId, msg.sender)));
    }

    function _startTokenId() override internal pure virtual returns (uint256) {
        return 1;
    }   
    
    function _mintRobot(address to, uint256 numToMint) verifySupply(numToMint) private {
        uint256 startTokenId = _startTokenId() + _totalMinted();
        
        for(uint256 tokenId = startTokenId; tokenId < startTokenId + numToMint; tokenId++) {
            _saveNewRandomSeed(tokenId);
        }

        _safeMint(to, numToMint);
    } 
    
    /// @notice Mint robots
    function publicMintRobot() external returns (uint256 tokenId) {
        require(mintStatus == MintStatus.PUBLIC, "Public mint closed");

        // Check max mint first
        require(_numberMinted(msg.sender) + 1 <= maxTokensOwnableInWallet, "Exceeds max mints");
        
        // Calculate price before any state changes
        uint256 price = _getPrice(1);
        
        // Check allowance and balance
        require(secureMindToken.allowance(msg.sender, address(this)) >= price, "Insufficient SCM token allowance");
        require(secureMindToken.balanceOf(msg.sender) >= price, "Insufficient SCM token balance");
        
        bool success = secureMindToken.transferFrom(msg.sender, address(this), price);
        require(success, PaymentFailed());
        
        _mintRobot(msg.sender, 1);
        return (_totalMinted());
    }

    // taken from 'ERC721AQueryable.sol'
    function tokensOfOwner(address owner) external view returns (uint256[] memory) {
        unchecked {
            uint256 tokenIdsIdx;
            address currOwnershipAddr;
            uint256 tokenIdsLength = balanceOf(owner);
            uint256[] memory tokenIds = new uint256[](tokenIdsLength);
            TokenOwnership memory ownership;
            for (uint256 i = _startTokenId(); tokenIdsIdx != tokenIdsLength; ++i) {
                ownership = _ownershipAt(i);
                if (ownership.burned) {
                    continue;
                }
                if (ownership.addr != address(0)) {
                    currOwnershipAddr = ownership.addr;
                }
                if (currOwnershipAddr == owner) {
                    tokenIds[tokenIdsIdx++] = i;
                }
            }
            return tokenIds;
        }
    }

    function _getPrice(uint256 numPayable) private view returns (uint256) {
        uint256 numMintedAlready = _totalMinted();
        uint tierIndex = 0;

        for(uint i = mintSupplyLimits.length-1; i >= 0; --i ) {
            if (numMintedAlready >= mintSupplyLimits[i]) {
                tierIndex = i;
                break;
            }
        }

        return numPayable * mintPricing[tierIndex];
    }

    ///////////////////////////
    // -- GETTERS/SETTERS --
    ///////////////////////////
    function getNumMinted() external view returns (uint256) {
        return _totalMinted();
    }

    function getPrice(uint256 numToMint) external view returns (uint256) {
        return _getPrice(numToMint);
    }

    function numberMinted(address addr) external view returns(uint256){
        return _numberMinted(addr);
    }

    function setPricing(uint256[] calldata supply, uint256[] calldata pricing) external onlyOwner {
        require(mintSupplyLimits.length == pricing.length);

        mintSupplyLimits = supply;
        mintPricing = pricing;
    }

    function setTokenMaxPerWallet(uint256 maxTokens) external onlyOwner {
        maxTokensOwnableInWallet = maxTokens;
    }

    function setMaxTokenSupply(uint256 _maxTokenSupply) external onlyOwner {
        MAX_TOKEN_SUPPLY = _maxTokenSupply;
    }

    function setMintStatus(uint256 _status) external onlyOwner {
        mintStatus = MintStatus(_status);
    }

    function setContractRenderer(address newAddress) external onlyOwner {
        contractRenderer = IRobotRenderer(newAddress);
    }

    ///////////////////////////
    // -- TOKEN URI --
    ///////////////////////////
    function _tokenURI(uint256 tokenId) private view returns (string memory) {
        uint256 seed = seeds[tokenId];

        // get image
        string memory image = contractRenderer.getSVG(seed);
        string memory json = Base64.encode(
            bytes(string(
                abi.encodePacked(
                    '{"name": ', '"SecureMind Robot #', Strings.toString(tokenId),'",',
                    '"description": "SecureMind Robot is a 100% fully on-chain robot NFT collection specifically designed for the SecureMind.",',
                    '"attributes":[',
                        contractRenderer.getTraitsMetadata(seed),
                        _getStatsMetadata(seed),
                    '],',
                    '"image": "data:image/svg+xml;base64,', Base64.encode(bytes(image)), '"}' 
                )
            ))
        );

        return string(abi.encodePacked('data:application/json;base64,', json));
    }    
    
    function tokenURI(uint256 tokenId) override(ERC721A) public view verifyTokenId(tokenId) returns (string memory) { 
        return _tokenURI(tokenId);
    }
    
    function _randStat(uint256 seed, uint256 div, uint256 min, uint256 max) private pure returns (uint256) {
        // Ensure max > min to prevent underflow
        if (max <= min) return min;
        
        return min + (seed/div) % (max-min);
    }

    function _getStatsMetadata(uint256 seed) private pure returns (string memory) {
        string memory metadata = string(abi.encodePacked(
          '{"trait_type":"Battery Level", "display_type": "number", "value":', Strings.toString(_randStat(seed, 2, 1, 5)), '},',
          '{"trait_type":"Health", "display_type": "number", "value":', Strings.toString(_randStat(seed, 3, 1, 10)), '},',
          '{"trait_type":"Speed", "display_type": "number", "value":', Strings.toString(_randStat(seed, 4, 1, 10)), '},',
          '{"trait_type":"IQ Level", "display_type": "number", "value":', Strings.toString(_randStat(seed, 5, 1, 10)), '}'
        ));

        return metadata;
    }

    function withdrawSCMTokens(address to) public onlyOwner {
        uint256 contractSCMBalance = secureMindToken.balanceOf(address(this));
        secureMindToken.transfer(to, contractSCMBalance);
    }

    receive() external payable {
        revert DirectPaymentsNotAllowed();
    }
}