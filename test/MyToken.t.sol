//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address carol = makeAddr("carol");
    MyToken token;

    function setUp() public {
        token = new MyToken(1000 ether);
    }

    function test_Initialisation() public {
        assertEq(token.totalSupply(), 1000 ether);
        assertEq(token.balanceOf(address(this)), 1000 ether);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_ConstructorEmitsTransfer() public {
        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(address(0), address(this), 1000 ether);
        new MyToken(1000 ether);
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

    function test_Approve() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit MyToken.Approval(alice, bob, 30 ether);
        token.approve(bob, 30 ether);
        assertEq(token.balanceOf(alice), 50 ether);
        assertEq(token.balanceOf(bob), 0);
        assertEq(token.allowance(alice, bob), 30 ether);
    }

    function test_TransferFrom() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 30 ether);
        vm.prank(bob);
        token.transferFrom(alice, carol, 20 ether);
        // balanceOf(alice) = 30, balanceOf(bob) = 0, balanceOf(carol) = 20 ether, allowance(alice, bob) = 30 - 20 = 10 ether.
        assertEq(token.balanceOf(alice), 30 ether);
        assertEq(token.balanceOf(bob), 0);
        assertEq(token.allowance(alice, bob), 10 ether);
        assertEq(token.balanceOf(carol), 20 ether);
        assertEq(token.allowance(bob, alice), 0);
    }

    function test_TransferFromExactAllowance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 30 ether);
        vm.prank(bob);
        token.transferFrom(alice, carol, 30 ether);
        assertEq(token.balanceOf(alice), 20 ether);
        assertEq(token.balanceOf(bob), 0);
        assertEq(token.balanceOf(carol), 30 ether);
        assertEq(token.allowance(alice, bob), 0);
    }

    function test_TransferFromOverAllowance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 30 ether);
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientAllowance.selector, 30 ether, 30 ether + 1));
        vm.prank(bob);
        token.transferFrom(alice, carol, 30 ether + 1);
    }

    function test_TransferFromOverBalance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 80 ether);
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientBalance.selector, 50 ether, 50 ether + 1));
        vm.prank(bob);
        token.transferFrom(alice, carol, 50 ether + 1);
    }

    function test_ApproveReplacesOldAllowance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 30 ether);
        vm.prank(alice);
        token.approve(bob, 10 ether);
        assertEq(token.allowance(alice, bob), 10 ether);
    }

    function test_ApproveMoreThanBalance() public {
        token.transfer(alice, 50 ether);
        vm.prank(alice);
        token.approve(bob, 80 ether);
        assertEq(token.balanceOf(alice), 50 ether);
        assertEq(token.allowance(alice, bob), 80 ether);
    }

    function test_TransferZero() public {
        vm.expectEmit(true, true, false, true);
        emit MyToken.Transfer(bob, carol, 0);
        vm.prank(bob);
        token.transfer(carol, 0);
        assertEq(token.balanceOf(bob), 0);
        assertEq(token.balanceOf(carol), 0);
    }
}
