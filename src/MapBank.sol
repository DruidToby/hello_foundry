// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MapBank {
    mapping(address => uint256) public balances;

    event Deposited(address indexed who, uint256 amount);

    function deposit() public payable {
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function balanceOf(address who) public view returns (uint256) {
        return balances[who];
    }

}
