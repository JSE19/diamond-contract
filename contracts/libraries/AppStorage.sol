//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

struct StakeInfo{
    address owner;
    uint256 stakedAt;
    bool isStaked;   
}

struct BorrowInfo{
    address borrower;
    uint256 amount;
    uint256 borrowedAt;
    uint256 dueDate;
    uint256 collateralAmount;
    uint256 lendingRate;
    bool isRepaid;
}

struct MarketListing{
    address seller;
    uint256 price;
    bool isListed;
}
struct MultiSigTransaction{
    address destination;
    uint value;
    bytes data;
    bool isExecuted;
    uint confirmations;
}

struct AppStorage{

    //ERC721
    string name;
    string symbol;
    string baseURI;
    uint256 totalSupply;

    mapping(uint256 => address) tokenIdToOwner;
    mapping(address => uint256) addressToBalance;
    mapping(uint256 => address) tokenIdToApproved;
    mapping(address => mapping(address => bool)) isApprovedForAll;

    //STAKING
    uint256 rewardRatePerSecond;
    mapping(uint256 => StakeInfo) tokenIdToStake;
    

    //BORROWING
    mapping(uint256 => BorrowInfo) tokenIdToBorrow;

    //MARKETPLACE
    mapping(uint256 => MarketListing) tokenIdToMarketListing;

    //ERC20
    string erc20Name;
    string erc20Symbol;
    uint256 erc20TotalSupply;
    mapping(address => uint256) erc20AddressToBalance;
    mapping(address => mapping(address => uint256)) erc20Allowances;

    //MULTISIG
    address[] multisigOwners;
    uint256 quorum;
    uint256 transactionCount;
    mapping(uint => MultiSigTransaction) transactions;
    mapping(uint =>mapping(address=>bool)) isConfirmed;
    mapping (address => bool) isOwner;

}