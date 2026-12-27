//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Attacker} from "../src/Attacker.sol";
import {VulnerableBank} from "../src/VulnerableBank.sol";

contract AttackerTest is Test {
    Attacker attackContract;
    VulnerableBank bank;
    address alice = makeAddr("alice");
    address mallory = makeAddr("mallory");

    function setUp() public {
        bank = new VulnerableBank();
        attackContract = new Attacker(bank);
    }

    function test_AttackFails() public {
        vm.deal(alice, 2 ether);
        vm.deal(mallory, 1 ether); // initializing the moneys

        vm.prank(alice);
        bank.deposit{value: 2 ether}();

        vm.prank(mallory);
        vm.expectRevert(VulnerableBank.SendFailed.selector);
        attackContract.attack{value: 1 ether}();

        assertEq(address(bank).balance, 2 ether);
        assertEq(mallory.balance, 1 ether);
        assertEq(address(attackContract).balance, 0 ether);
        assertEq(bank.balances(alice), 2 ether);

        vm.prank(alice);
        bank.withdrawAll();
        assertEq(bank.balances(alice), 0);
        assertEq(address(bank).balance, 0);
        assertEq(alice.balance, 2 ether);
    }
}
