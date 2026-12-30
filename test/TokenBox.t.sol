//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";
import {TokenBox} from "../src/TokenBox.sol";

contract TokenBoxTest is Test {
    address alice = makeAddr("alice");
    MyToken token;
    TokenBox tokenBox;

    function setUp() public {
        token = new MyToken(1000 ether);
        tokenBox = new TokenBox(address(token));
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(address(tokenBox), 30 ether);
    }

    function test_DepositsSuccessful() public {
        vm.prank(alice);
        tokenBox.deposit(20 ether);
        assertEq(token.balanceOf(alice), 30 ether);
        assertEq(token.balanceOf(address(tokenBox)), 20 ether);
        assertEq(token.allowance(alice, address(tokenBox)), 10 ether);
        assertEq(tokenBox.deposits(alice), 20 ether);
    }

    function test_DepositsMoreThanAllowance() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientAllowance.selector, 30 ether, 30 ether + 1));
        tokenBox.deposit(30 ether + 1);
        assertEq(tokenBox.deposits(alice), 0 ether);
    }
}
