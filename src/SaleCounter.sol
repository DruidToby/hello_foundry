// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract SaleCounter {
    uint256 public sold;

    function sell(uint256 amount) public {
        sold += amount;
    }
}
