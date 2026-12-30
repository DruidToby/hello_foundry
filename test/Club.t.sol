// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";
import {Club} from "../src/Club.sol";

contract ClubTest is Test {
    Club club;
    MyToken token;
    address alice = makeAddr("alice");

    function setUp() public {
        token = new MyToken(1000 ether);
        club = new Club(address(token));
    }

    function test_ExactMinimumQualify() public {
        token.transfer(alice, 10 ether);
        assertEq(club.isMember(alice), true);
    }

    function test_OneBelowMinimumQualify() public {
        token.transfer(alice, 10 ether - 1);
        assertEq(club.isMember(alice), false);
    }

    function test_NoTokenNotQualify() public {
        assertEq(club.isMember(alice), false);
    }
}
