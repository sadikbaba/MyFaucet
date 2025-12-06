// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {myFaucet} from "src/faucet.sol";

contract testMyfauce is Test {
    myFaucet public _faucet;
  

    function setUp() public {
        _faucet = new myFaucet();
    }

    function testTransferOwnership() public {
        _faucet.transferOwnership(address(1));
    }

    function testrenouceOwnership() public {
        _faucet.renoucedownership();
    }

}
