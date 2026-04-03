// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AppStorage} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract SVGFacet {
    AppStorage internal s;

    
    function uintToHexColor(uint256 _value) internal pure returns (string memory) {
        bytes memory buffer = new bytes(6);
        bytes memory alphabet = "0123456789ABCDEF";
        for (uint256 i = 0; i < 6; i++) {
            buffer[5 - i] = alphabet[(_value >> (i * 4)) & 0xf];
        }
        return string(buffer);
    }

    function generateSVG(uint256 _tokenId) public pure returns (string memory) {
       
        string memory color1 = uintToHexColor(uint256(keccak256(abi.encodePacked("COL1", _tokenId))));
        string memory color2 = uintToHexColor(uint256(keccak256(abi.encodePacked("COL2", _tokenId))));

        return string(abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300">',
            '<rect width="300" height="300" fill="#', color1, '"/>',
            '<circle cx="150" cy="150" r="80" fill="#', color2, '"/>',
            '<text x="50%" y="50%" dominant-baseline="middle" text-anchor="middle" fill="white" font-size="24">ID: ',
            toString(_tokenId),
            '</text></svg>'
        ));
    }

   
    function tokenURI(uint256 _tokenId) external view returns (string memory) {
        require(s.tokenIdToOwner[_tokenId] != address(0), "Nonexistent token");
        
        string memory svg = generateSVG(_tokenId);
        
        return string(abi.encodePacked("data:image/svg+xml;base64,", svg)); 
    }

    
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
}