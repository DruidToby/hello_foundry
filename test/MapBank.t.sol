// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;
import {Test} from "forge-std/Test.sol";
import {MapBank} from "../src/MapBank.sol";

contract MapBankTest is Test {
    MapBank mapBank;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    event Deposited(address indexed who, uint256 amount);

    function setUp() public {
        mapBank = new MapBank();
    }

    function test_DepositDifferentAccount() public {
        vm.deal(alice, 1 ether);
        vm.deal(bob, 1 ether);

        vm.prank(alice);
        mapBank.deposit{value: 0.001 ether}();

        vm.prank(bob);
        mapBank.deposit{value: 0.002 ether}();

        mapBank.deposit{value: 0.003 ether}();

        assertEq(mapBank.balanceOf(alice), 0.001 ether);
        assertEq(mapBank.balanceOf(bob), 0.002 ether);
        assertEq(mapBank.balanceOf(address(this)), 0.003 ether);
    }

    function test_DepositEmitsEvent() public {
        vm.deal(alice, 1 ether);
        vm.expectEmit(true, false, false, true);
        emit Deposited(alice, 0.001 ether);
        vm.prank(alice);
        mapBank.deposit{value: 0.001 ether}(); // the real call
    }

    function test_DepositMinimum() public {
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        vm.expectRevert();
        mapBank.deposit{value: 0.00001 ether}();
    }

    function test_DepositOneWeiBelowMinimum() public {
        uint256 min = mapBank.MIN_DEPOSIT();
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(MapBank.TooSmall.selector, min - 1, min));
        mapBank.deposit{value: min - 1}();
    }

    function test_DepositExactlyMinimum() public {
        uint256 min = mapBank.MIN_DEPOSIT();
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        mapBank.deposit{value: min}();
        assertEq(mapBank.balanceOf(alice), min);
    }
}
