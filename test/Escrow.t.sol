// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Escrow.sol";

contract EscrowTest is Test {
    Escrow escrow;
    address buyer  = address(1);
    address seller = address(2);
    address arb    = address(3);

    function setUp() public { escrow = new Escrow(); }

    function test_full_flow() public {
        vm.deal(buyer, 1 ether);
        vm.prank(buyer);
        uint256 id = escrow.create(seller, arb);

        vm.prank(buyer);
        escrow.fund{value: 1 ether}(id);

        vm.prank(buyer);
        escrow.release(id);

        assertEq(seller.balance, 1 ether);
    }

    function test_dispute_refund() public {
        vm.deal(buyer, 1 ether);
        vm.prank(buyer); uint256 id = escrow.create(seller, arb);
        vm.prank(buyer); escrow.fund{value: 1 ether}(id);
        vm.prank(buyer); escrow.dispute(id);
        vm.prank(arb);   escrow.refund(id);
        assertEq(buyer.balance, 1 ether);
    }
}
