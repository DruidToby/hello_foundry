// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Tip {
    address public owner;
    address public lastTipper;
    uint256 public lastTip;
    
    constructor() {
        owner = msg.sender;
    }
    
    function tip() external payable {
        require(msg.value >= 0.001 ether, "Tip too small");
        lastTipper = msg.sender;
        lastTip = msg.value;
    }
}

