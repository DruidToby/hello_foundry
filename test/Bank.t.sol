// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";

contract Bank {
    uint256 public total;

    function deposit() public payable {
        require(msg.value >= 0.001 ether, "Too small");
        total += msg.value;
    }
}

contract BankTest is Test {
    Bank bank;

    function setUp() public {
        bank = new Bank();
    }

    function test_RevertWhenTooSmall() public {
        vm.expectRevert("Too small"); // 1. announce: the NEXT call must revert with this message
        bank.deposit{value: 0.0001 ether}(); // 2. the call that should revert
    }

    function test_DepositExactMinimum() public {
        bank.deposit{value: 0.001 ether}();
        uint256 t = bank.total();
        assertEq(t, 0.001 ether);
    }

    function test_RevertOneWeiBelow() public {
        vm.expectRevert("Too small");
        bank.deposit{value: 0.001 ether - 1}();
    }
}
