//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface IToken {
    function balanceOf(address holder) external view returns (uint256);
}

contract Club {
    IToken public theToken;
    uint256 public constant MIN_TOKENS = 10 ether;

    constructor(address tokenAddress) {
        theToken = IToken(tokenAddress);
    }

    function isMember(address user) public view returns (bool) {
        return theToken.balanceOf(user) >= MIN_TOKENS;
    }
}
