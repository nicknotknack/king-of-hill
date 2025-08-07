// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../contracts/YourContract.sol";

contract YourContractTest is Test {
    YourContract public yourContract;

    function setUp() public {
        yourContract = new YourContract(vm.addr(1));
    }

    function testOwnerIsSetCorrectly() public {
        assertEq(yourContract.owner(), vm.addr(1));
    }

    function testDonateIncreasesUserDonationAndEmitsEvent() public {
        address donator = vm.addr(2);
        vm.deal(donator, 1 ether);

        vm.prank(donator);
        vm.expectEmit(true, false, false, true);
        emit YourContract.UserDonate(donator, 0.5 ether);
        yourContract.donate{value: 0.5 ether}();

        assertEq(yourContract.userDonations(donator), 0.5 ether);
    }

    function testDonateAddsDonatorToArray() public {
        address donator = vm.addr(3);
        vm.deal(donator, 1 ether);

        vm.prank(donator);
        yourContract.donate{value: 0.1 ether}();

        // Donator should be at index 0
        assertEq(yourContract.donators(0), donator);
    }

    function testDonateDoesNotDuplicateDonator() public {
        address donator = vm.addr(4);
        vm.deal(donator, 2 ether);

        vm.startPrank(donator);
        yourContract.donate{value: 0.1 ether}();
        yourContract.donate{value: 0.2 ether}();
        vm.stopPrank();

        // Only one entry in donators array
        assertEq(yourContract.donators(0), donator);
        // Should revert if we try to access index 1
        vm.expectRevert();
        yourContract.donators(1);
    }

    function testGetTopDonatorReturnsCorrectAddress() public {
        address donator1 = vm.addr(5);
        address donator2 = vm.addr(6);
        vm.deal(donator1, 1 ether);
        vm.deal(donator2, 1 ether);

        vm.prank(donator1);
        yourContract.donate{value: 0.2 ether}();

        vm.prank(donator2);
        yourContract.donate{value: 0.5 ether}();

        (address topDonator, uint256 topDonation) = yourContract
            .getTopDonator();
        assertEq(topDonator, donator2);
        assertEq(topDonation, 0.5 ether);
    }

    function testGetTopDonatorReturnsZeroWhenNoDonations() public {
        (address topDonator, uint256 topDonation) = yourContract
            .getTopDonator();
        assertEq(topDonator, address(0));
        assertEq(topDonation, 0);
    }

    function testWithdrawByOwnerTransfersBalance() public {
        address owner = vm.addr(1);
        address donator = vm.addr(7);
        vm.deal(donator, 1 ether);

        // Donate some ether
        vm.prank(donator);
        yourContract.donate{value: 0.4 ether}();

        uint256 ownerBalanceBefore = owner.balance;
        vm.prank(owner);
        yourContract.withdraw();

        assertEq(owner.balance, ownerBalanceBefore + 0.4 ether);
        assertEq(address(yourContract).balance, 0);
    }

    function testWithdrawByNonOwnerReverts() public {
        address donator = vm.addr(8);
        vm.deal(donator, 1 ether);

        vm.prank(donator);
        yourContract.donate{value: 0.2 ether}();

        // Try to withdraw as non-owner
        vm.prank(donator);
        vm.expectRevert("Not the Owner");
        yourContract.withdraw();
    }

    function testReceiveFunctionAcceptsEther() public {
        address sender = vm.addr(9);
        vm.deal(sender, 1 ether);

        vm.prank(sender);
        (bool sent, ) = address(yourContract).call{value: 0.3 ether}("");
        assertTrue(sent);
        assertEq(address(yourContract).balance, 0.3 ether);
    }
}
