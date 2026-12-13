// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Tip} from "../src/Tip.sol";

contract TipTest is Test {
    Tip tipContract;

    function setUp() public {
        tipContract = new Tip();
    }

    function test_OwnerIsDeployer() public view {
        assertEq(tipContract.owner(), address(this));
    }

    function test_TipExactMinimum() public {
        address alice = makeAddr("alice");
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        tipContract.tip{value: 0.001 ether}();
        assertEq(tipContract.lastTipper(), alice);
        assertEq(tipContract.lastTip(), 0.001 ether);
    }
}
