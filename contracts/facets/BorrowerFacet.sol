// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AppStorage, BorrowInfo} from "../libraries/AppStorage.sol";

contract BorrowerFacet {
    AppStorage internal s;

    event NFTListedForLending(uint256 indexed tokenId, uint256 fee, uint256 collateral, uint256 duration);
    event NFTBorrowed(uint256 indexed tokenId, address indexed borrower, uint256 dueDate);
    event NFTReturned(uint256 indexed tokenId);
    event CollateralForfeited(uint256 indexed tokenId, address indexed lender);

    
    function listForLending(uint256 _tokenId, uint256 _fee, uint256 _collateral, uint256 _duration) external {
        require(s.tokenIdToOwner[_tokenId] == msg.sender, "Not owner");

        
        
        s.tokenIdToBorrow[_tokenId] = BorrowInfo({
            borrower: address(0),
            amount: _collateral, 
            borrowedAt: 0,
            dueDate: _duration,
            collateralAmount: _collateral,
            lendingRate: _fee,
            isRepaid: false
        });

        

        s.tokenIdToOwner[_tokenId] = address(this);
        s.addressToBalance[msg.sender] -= 1;
        s.addressToBalance[address(this)] += 1;

        emit NFTListedForLending(_tokenId, _fee, _collateral, _duration);
    }

    
    function borrowNFT(uint256 _tokenId) external {
        BorrowInfo storage info = s.tokenIdToBorrow[_tokenId];
        require(info.borrower == address(0), "Already borrowed");
        
        uint256 collateral = info.amount;
        
        require(s.erc20AddressToBalance[msg.sender] >= collateral, "Insufficient collateral");

        // Take Collateral
        s.erc20AddressToBalance[msg.sender] -= collateral;
        s.erc20AddressToBalance[address(this)] += collateral;

        // Set Borrow details
        info.borrower = msg.sender;
        info.borrowedAt = block.timestamp;
        info.dueDate = block.timestamp + info.dueDate; 

        
        s.tokenIdToOwner[_tokenId] = msg.sender;
        s.addressToBalance[address(this)] -= 1;
        s.addressToBalance[msg.sender] += 1;

        emit NFTBorrowed(_tokenId, msg.sender, info.dueDate);
    }

    // 3. Return or Forfeit
    function returnNFT(uint256 _tokenId) external {
        BorrowInfo storage info = s.tokenIdToBorrow[_tokenId];
        require(msg.sender == info.borrower, "Not the borrower");

        if (block.timestamp <= info.dueDate) {
            // Returned on time: Give collateral back to borrower
            s.erc20AddressToBalance[address(this)] -= info.amount;
            s.erc20AddressToBalance[msg.sender] += info.amount;
        } else {
            
            address lender = s.tokenIdToStake[_tokenId].owner; 
            s.erc20AddressToBalance[address(this)] -= info.amount;
            s.erc20AddressToBalance[lender] += info.amount;
            emit CollateralForfeited(_tokenId, lender);
        }

        // Return NFT to Diamond or Lender
        address originalOwner = s.tokenIdToStake[_tokenId].owner;
        s.tokenIdToOwner[_tokenId] = originalOwner;
        s.addressToBalance[msg.sender] -= 1;
        s.addressToBalance[originalOwner] += 1;

        delete s.tokenIdToBorrow[_tokenId];
        emit NFTReturned(_tokenId);
    }
}