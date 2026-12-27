// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableBank {
    mapping(address => uint256) public balances;

    error SendFailed();

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdrawAll() public {
        uint256 amount = balances[msg.sender]; //save the caller's balance in a local variable amount

        balances[msg.sender] = 0;

        (bool ok,) = payable(msg.sender).call{value: amount}(""); //send amount to the caller
        if (!ok) revert SendFailed(); //revert with SendFailed() if the transfer failed
    }
}
