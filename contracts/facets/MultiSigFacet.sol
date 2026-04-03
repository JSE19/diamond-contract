// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.3;
import {AppStorage, MultiSigTransaction} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";
contract MultiSigFacet{
    AppStorage internal aS;

    event Submission(uint256 indexed transactionId);
    event Confirmation(address indexed sender, uint256 indexed transactionId);
    event Execution(uint256 indexed transactionId);
    event ExecutionFailure(uint256 indexed transactionId);

    error NotAnOwner();
    error TransactionDoesNotExist();
    error TransactionAlreadyExecuted();
    error AlreadyConfirmedByYou();
    error AddressZero();
    error IncompleteQuorum();
    error OwnersRequired();
    error InvalidQuorum();
    error AlreadyAnOwner();

    modifier onlyOwner{
        require(aS.isOwner[msg.sender], NotAnOwner());
        _;
    }

    modifier transactionExists(uint _txId){
        require(aS.transactions[_txId].destination != address(0), TransactionDoesNotExist());
        _;
    }

    modifier notExecuted(uint _txId){
        require(!aS.transactions[_txId].isExecuted, TransactionAlreadyExecuted());
        _;
    }

    modifier notConfirmed(uint _txId){
        require(!aS.isConfirmed[_txId][msg.sender],  AlreadyConfirmedByYou());
        _;

    }

    function submitTransaction(address _destination, uint _amount, bytes memory _data) external onlyOwner returns(uint transId) {
        require(_destination != address(0), AddressZero());
        transId =aS.transactionCount;
        aS.transactions[transId] = MultiSigTransaction({
            destination: _destination,
            value: _amount,
            data:_data,
            isExecuted:false,
            confirmations:0
        });

        aS.transactionCount += 1;

        emit Submission(transId);
        confirmTransaction(transId);

    }

    function confirmTransaction(uint _txId) public onlyOwner notConfirmed(_txId) notExecuted(_txId) transactionExists(_txId){
        aS.transactions[_txId].confirmations +=1;
        aS.isConfirmed[_txId][msg.sender] = true;

        emit Confirmation(msg.sender, _txId);

    }

    function executeTransaction(uint _txId) public onlyOwner transactionExists(_txId) notExecuted(_txId){
        require(aS.transactions[_txId].confirmations >=aS.quorum, IncompleteQuorum() );

        MultiSigTransaction storage txn = aS.transactions[_txId];
        txn.isExecuted = true;

        (bool success, ) = txn.destination.call{value: txn.value}(txn.data);
        if(success){
            emit Execution(_txId);
        }else {
            emit ExecutionFailure(_txId);
            txn.isExecuted = false;
        }
    }

    function getQuorum() external view returns(uint){
        return aS.quorum;
    }

    function initMultiSig(address[] memory _owners, uint256 _quorum) external {
        LibDiamond.enforceIsContractOwner();
        require(_owners.length > 0, OwnersRequired());
        require(_quorum > 0 && _quorum <= _owners.length, InvalidQuorum());

        for (uint i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), AddressZero());
            require(!aS.isOwner[owner], AlreadyAnOwner());

            aS.isOwner[owner] = true;
            aS.multisigOwners.push(owner);
        }
        aS.quorum = _quorum;
    }
}
