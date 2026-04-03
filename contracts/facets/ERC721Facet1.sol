// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AppStorage} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";
//import {IERC165} from "../interfaces/IERC165.sol";
import {IERC721} from "../interfaces/IERC721.sol";

contract ERC721Facet is IERC721 {
    AppStorage internal appSt;

    error AddressZero();
    error TokenDoesNotExist();
    error NotOwnerNorApproved();

    

    function balanceOf(address _owner) external view override returns (uint256) {
        require(_owner != address(0), AddressZero());
        return appSt.addressToBalance[_owner];
    }

    function ownerOf(uint256 _tokenId) external view override returns (address) {
        address owner = appSt.tokenIdToOwner[_tokenId];
        require(owner != address(0), TokenDoesNotExist());
        return owner;
    }

    function getApproved(uint256 _tokenId) external view override returns (address) {
        require(appSt.tokenIdToOwner[_tokenId] != address(0), TokenDoesNotExist());
        return appSt.tokenIdToApproved[_tokenId];
    }

    function isApprovedForAll(address _owner, address _operator) external view override returns (bool) {
        return appSt.isApprovedForAll[_owner][_operator];
    }


    function approve(address _to, uint256 _tokenId) external override {
        address owner = appSt.tokenIdToOwner[_tokenId];
        require(owner != address(0), TokenDoesNotExist());
        require(
            msg.sender == owner || appSt.isApprovedForAll[owner][msg.sender],
            NotOwnerNorApproved()
        );
        appSt.tokenIdToApproved[_tokenId] = _to;
        emit Approval(owner, _to, _tokenId);
    }

    function setApprovalForAll(address _operator, bool _approved) external override {
        require(_operator != msg.sender, "ERC721: approve to caller");
        appSt.isApprovedForAll[msg.sender][_operator] = _approved;
        emit ApprovalForAll(msg.sender, _operator, _approved);
    }

    function transferFrom(address _from, address _to, uint256 _tokenId) external override {
        address owner = appSt.tokenIdToOwner[_tokenId];
        require(owner != address(0), TokenDoesNotExist());
        require(owner == _from, "ERC721: transfer from incorrect owner");
        require(_to != address(0), AddressZero());
        require(
            msg.sender == owner ||
            appSt.tokenIdToApproved[_tokenId] == msg.sender ||
            appSt.isApprovedForAll[owner][msg.sender],
            NotOwnerNorApproved()
        );

        appSt.addressToBalance[_from] -= 1;
        appSt.addressToBalance[_to] += 1;
        appSt.tokenIdToOwner[_tokenId] = _to;
        appSt.tokenIdToApproved[_tokenId] = address(0);

        emit Transfer(_from, _to, _tokenId);
    }

    function tokenURI(uint256 _tokenId) external view returns (string memory) {
        require(appSt.tokenIdToOwner[_tokenId] != address(0), TokenDoesNotExist());
        return appSt.baseURI;
    }

    function mint(address _to) external {
        LibDiamond.enforceIsContractOwner();
        require(_to != address(0), AddressZero());
        appSt.totalSupply += 1;
        uint256 tokenId = appSt.totalSupply;
        appSt.tokenIdToOwner[tokenId] = _to;
        appSt.addressToBalance[_to] += 1;
        emit Transfer(address(0), _to, tokenId);
    }


    function initialize(string memory _name, string memory _symbol, string memory _baseURI) external {
        require(bytes(appSt.name).length == 0, "ERC721: already initialized");
        appSt.name = _name;
        appSt.symbol = _symbol;
        appSt.baseURI = _baseURI;
    }

    // function supportsInterface(bytes4 interfaceId) external pure returns (bool) {
    //     return interfaceId == type(IERC165).interfaceId || interfaceId == type(IERC721).interfaceId;
    // }
}
