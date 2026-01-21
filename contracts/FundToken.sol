// SPDX-License-Identifier: GPL-3.0

pragma solidity ^0.8.7;

contract FundToken {
    // 通证名字
    string public tokenName;
    // 通证简称
    string public tokenSymbol;
    // 通证的发行量
    uint256 public totalSupply;
    // owner地址
    address public owner;
    // balance adress => uint256
    mapping (address => uint256) public balances;

    constructor(string memory _tokenName, string memory _tokenSymbol) {
        tokenName = _tokenName;
        tokenSymbol = _tokenSymbol;
        owner = msg.sender;
    }

    function mint(uint256 amountToMint) public {
        balances[msg.sender] += amountToMint;
        totalSupply += amountToMint;
    }

    function transfer(address payee, uint256 amount) public {
        require(balances[msg.sender] >= amount, "you do not have enough balance to transfer");
        balances[msg.sender] -= amount;
        balances[payee] += amount;
    }

    function balanceOf(address addr) public view returns(uint256) {
        return balances[addr];
    }
}