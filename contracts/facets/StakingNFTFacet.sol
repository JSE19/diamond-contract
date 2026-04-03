// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AppStorage, StakeInfo} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract StakingFacet {
    AppStorage internal aS;
    

    event NFTStaked(address indexed owner, uint256 indexed tokenId);
    event NFTUnstaked(address indexed owner, uint256 indexed tokenId, uint256 reward);

    error NotOwner();
    error AlreadyStaked();
    error NotStaked();
    error MustBeAdmin();
    
    function stakeNFT(uint256 _tokenId) external {
        require(aS.tokenIdToOwner[_tokenId] == msg.sender, NotOwner());
        require(!aS.tokenIdToStake[_tokenId].isStaked, AlreadyStaked());

        
        aS.tokenIdToStake[_tokenId] = StakeInfo({
            owner: msg.sender,
            stakedAt: block.timestamp,
            isStaked: true
        });

        
        aS.tokenIdToOwner[_tokenId] = address(this);
        aS.addressToBalance[msg.sender] -= 1;
        aS.addressToBalance[address(this)] += 1;

        emit NFTStaked(msg.sender, _tokenId);
    }

    
    function unstakeNFT(uint256 _tokenId) external {
        StakeInfo storage stake = aS.tokenIdToStake[_tokenId];
        require(stake.isStaked, NotStaked());
        require(stake.owner == msg.sender, NotOwner());

        
        uint256 stakingDuration = block.timestamp - stake.stakedAt;
        uint256 rewardAmount = stakingDuration * aS.rewardRatePerSecond;

       
        stake.isStaked = false;

        
        aS.tokenIdToOwner[_tokenId] = msg.sender;
        aS.addressToBalance[address(this)] -= 1;
        aS.addressToBalance[msg.sender] += 1;

        
        if (rewardAmount > 0) {
            aS.erc20TotalSupply += rewardAmount;
            aS.erc20AddressToBalance[msg.sender] += rewardAmount;
            
        }

        emit NFTUnstaked(msg.sender, _tokenId, rewardAmount);
    }

    

    // Only the MultiSig can change the reward rate
    function setRewardRate(uint256 _newRate) external {
        require(msg.sender == address(this), MustBeAdmin());
        aS.rewardRatePerSecond = _newRate;
    }
}