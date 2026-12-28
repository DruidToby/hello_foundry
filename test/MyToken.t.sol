//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    MyToken token;

    function setUp() public {
        token = new MyToken(1000 ether);
    }

    function test_Initialisation() public {
        assertEq(token.totalSupply(), 1000 ether);
        assertEq(token.balanceOf(address(this)), 1000 ether);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_Transfer() public {
        token.transfer(alice, 50 ether);

        assertEq(token.totalSupply(), 1000 ether);
        assertEq(token.balanceOf(address(this)), 950 ether);
        assertEq(token.balanceOf(alice), 50 ether);
    }

    function test_TransferExactBalance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.transfer(bob, 50 ether);

        assertEq(token.balanceOf(alice), 0);
        assertEq(token.balanceOf(bob), 50 ether);
    }

    function test_TransferOneUnitTooMuch() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientBalance.selector, 50 ether, 50 ether + 1));
        token.transfer(bob, 50 ether + 1);
    }

    function test_TransferEmit() public {
        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(address(this), alice, 50 ether);
        token.transfer(alice, 50 ether);

        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(alice, bob, 50 ether);
        vm.prank(alice);
        token.transfer(bob, 50 ether);
    }

    function test_Metadata() public {
        assertEq(token.name(), "Non Slippage Asset");
        assertEq(token.symbol(), "NSA");
        assertEq(token.decimals(), 18);
    }
}
