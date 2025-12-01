// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    uint256 number = 1;
    FundMe fundMe;

    address immutable USER1 = makeAddr("user1");
    uint256 constant SEND_VALUE = 1e17;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        deal(USER1, 10_000 ether);
    }

    function test_minDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function test_ownerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function test_priceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function test_fundsFailesWithoutEnoughEth() public {
        // next line must revert
        vm.expectRevert();
        // should faile without enough value
        fundMe.fund();
    }

    function test_FundUpdateFundedDataStructure() public {
        vm.prank(USER1);

        fundMe.fund{value: SEND_VALUE}();

        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER1);
        assertEq(amountFunded, SEND_VALUE);
    }

    function test_AddsFunderToArrayOfFunders() public {
        vm.prank(USER1);

        fundMe.fund{value: SEND_VALUE}();

        address funder = fundMe.getFunders(0);
        assertEq(funder, USER1);
    }

    modifier fundedBy(address USER, uint256 VALUE) {
        vm.prank(USER1);
        fundMe.fund{value: VALUE}();
        _;
    }

    function test_onlyOwnerCanWithdraw() public fundedBy(USER1, SEND_VALUE) {
        //
        vm.prank(USER1);
        vm.expectRevert();

        fundMe.withdraw();
    }

    function test_withdrawWithSingleFunder() public fundedBy(USER1, SEND_VALUE) {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        assertEq(startingFundMeBalance, SEND_VALUE);

        // Action
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);
        assertEq(endingFundMeBalance, 0);
    }

    function test_withdrawFromMultipleFunders() public {
        //arrange
        uint160 numberOfFunders = 10;
        uint160 startingIndex = 1;

        for (uint160 i = startingIndex; i <= numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        assertEq(address(fundMe).balance, SEND_VALUE * 10);

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // actions
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        //assert
        assertEq(address(fundMe).balance, 0); // should empty after withdraw
        assertEq(startingOwnerBalance + startingFundMeBalance, fundMe.getOwner().balance);
    }

    function test_withdrawFromMultipleFundersCheaper() public {
        // arrage
        uint160 numberOfFunders = 10;
        uint160 startingIndex = 1;

        for (uint160 i = startingIndex; i <= numberOfFunders; i++) {
            address currentAddress = address(i);
            hoax(currentAddress, SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Actions
        vm.startPrank(fundMe.getOwner());
        fundMe.withdrawCheaper();
        vm.stopPrank();

        //assert
        assertEq(address(fundMe).balance, 0);
        assertEq(fundMe.getOwner().balance, startingOwnerBalance + startingFundMeBalance);
    }
}

