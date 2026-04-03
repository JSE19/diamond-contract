// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.3;

import {AppStorage} from "../libraries/AppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract ERC20Facet{
    AppStorage internal aS;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function name() external view returns (string memory) { return aS.erc20Name; }
    function symbol() external view returns (string memory) { return aS.erc20Symbol; }
    function decimals() external pure returns (uint8) { return 18; }
    function totalSupply() external view returns (uint256) { return aS.erc20TotalSupply; }

    function tokenBalanceOf(address _account) external view returns (uint256) {
        return aS.erc20AddressToBalance[_account];
    }

    function transfer(address _to, uint256 _amount) external returns (bool) {
        _transfer(msg.sender, _to, _amount);
        return true;
    }

    function allowance(address _owner, address _spender) external view returns (uint256) {
        return aS.erc20Allowances[_owner][_spender];
    }

    function approve(address _spender, uint256 _amount) external returns (bool) {
        aS.erc20Allowances[msg.sender][_spender] = _amount;
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    function transferFrom(address _from, address _to, uint256 _amount) external returns (bool) {
        uint256 currentAllowance = aS.erc20Allowances[_from][msg.sender];
        require(currentAllowance >= _amount, "ERC20: transfer amount exceeds allowance");

        aS.erc20Allowances[_from][msg.sender] -= _amount;
        _transfer(_from, _to, _amount);
        return true;
    }

    
    function _transfer(address _from, address _to, uint256 _amount) internal {
        require(_from != address(0), "ERC20: transfer from zero");
        require(_to != address(0), "ERC20: transfer to zero");
        require(aS.erc20AddressToBalance[_from] >= _amount, "ERC20: insufficient balance");

        aS.erc20AddressToBalance[_from] -= _amount;
        aS.erc20AddressToBalance[_to] += _amount;
        emit Transfer(_from, _to, _amount);
    }

    
    function mintERC20(address _to, uint256 _amount) external {
       
        require(msg.sender == address(this), "Must be called by MultiSig");
        
        aS.erc20TotalSupply += _amount;
        aS.erc20AddressToBalance[_to] += _amount;
        emit Transfer(address(0), _to, _amount);
    }
}