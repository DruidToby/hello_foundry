// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;
import {Test} from "forge-std/Test.sol";
import {MapBank} from "../src/MapBank.sol";
import {DoorBell} from "../src/DoorBell.sol";

contract DoorBellTest is Test {
    DoorBell public doorBell;

    function setUp() public {
        doorBell = new DoorBell();
    }

    function test_ReceiveCountsEth() public {
        (bool ok,) = address(doorBell).call{value: 0.3 ether}("");
        assertEq(ok, true);
        (ok,) = address(doorBell).call{value: 0 wei}("");
        assertEq(ok, true);

        assertEq(doorBell.rings(), 2);
        assertEq(doorBell.total(), 0.3 ether);
    }

    function test_MapBankRejectsPlainEth() public {
        MapBank mapBank;
        mapBank = new MapBank();
        (bool ok,) = address(mapBank).call{value: 1 ether}("");
        assertEq(ok, false);
    }
}
