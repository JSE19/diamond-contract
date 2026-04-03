// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AppStorage, MarketListing} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract MarketplaceFacet {
    AppStorage internal aS;

    event NFTListed(address indexed seller, uint256 indexed tokenId, uint256 price);
    event NFTSold(address indexed buyer, address indexed seller, uint256 indexed tokenId, uint256 price);
    event ListingCancelled(uint256 indexed tokenId);

    error NotOwner();
    error NotListed();
    error PriceMustBeAboveZero();
    error InsufficientBalance();

    
    function listNFT(uint256 _tokenId, uint256 _price) external {
        require(aS.tokenIdToOwner[_tokenId] == msg.sender, NotOwner());
        require(_price > 0, PriceMustBeAboveZero());

        
        aS.tokenIdToMarketListing[_tokenId] = MarketListing({
            seller: msg.sender,
            price: _price,
            isListed: true
        });

        
        aS.tokenIdToOwner[_tokenId] = address(this);
        aS.addressToBalance[msg.sender] -= 1;
        aS.addressToBalance[address(this)] += 1;

        emit NFTListed(msg.sender, _tokenId, _price);
    }

    
    function buyNFT(uint256 _tokenId) external {
        MarketListing storage listing = aS.tokenIdToMarketListing[_tokenId];
        require(listing.isListed, NotListed());
        
        uint256 price = listing.price;
        address seller = listing.seller;
        address buyer = msg.sender;

        require(aS.erc20AddressToBalance[buyer] >= price, InsufficientBalance());
        require(buyer != seller, "Market: Cannot buy your own NFT");

        
        aS.erc20AddressToBalance[buyer] -= price;
        aS.erc20AddressToBalance[seller] += price;

        
        aS.tokenIdToOwner[_tokenId] = buyer;
        aS.addressToBalance[address(this)] -= 1;
        aS.addressToBalance[buyer] += 1;

        
        delete aS.tokenIdToMarketListing[_tokenId];

        emit NFTSold(buyer, seller, _tokenId, price);
    }

    
    function cancelListing(uint256 _tokenId) external {
        MarketListing storage listing = aS.tokenIdToMarketListing[_tokenId];
        require(listing.isListed, "Market: Not listed");
        require(listing.seller == msg.sender, "Market: Not the seller");

        
        aS.tokenIdToOwner[_tokenId] = msg.sender;
        aS.addressToBalance[address(this)] -= 1;
        aS.addressToBalance[msg.sender] += 1;

       
        delete aS.tokenIdToMarketListing[_tokenId];

        emit ListingCancelled(_tokenId);
    }

    
    function updateListingPrice(uint256 _tokenId, uint256 _newPrice) external {
        MarketListing storage listing = aS.tokenIdToMarketListing[_tokenId];
        require(listing.isListed, NotListed());
        require(listing.seller == msg.sender, NotOwner());
        require(_newPrice > 0, PriceMustBeAboveZero());

        listing.price = _newPrice;
        emit NFTListed(msg.sender, _tokenId, _newPrice);
    }
}