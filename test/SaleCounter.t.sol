// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {SaleCounter} from "../src/SaleCounter.sol";

contract SaleCounterTest is Test {
    SaleCounter newCounter;
    SaleCounter usedCounter;

    function setUp() public {
        newCounter = new SaleCounter();
        usedCounter = new SaleCounter();
        usedCounter.sell(1);
    }

    function test_FirstSale() public {
        newCounter.sell(10);
    }

    function test_SecondSale() public {
        usedCounter.sell(10);
    }
}
