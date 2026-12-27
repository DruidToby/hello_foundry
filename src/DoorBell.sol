// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DoorBell {
    uint256 public rings;
    uint256 public total;

    receive() external payable {
        rings += 1;
        total += msg.value;
    }
}
