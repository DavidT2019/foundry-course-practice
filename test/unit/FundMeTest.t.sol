// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    uint256 constant SEND_VALUE = 0.1 ether;
    address USER = makeAddr("user");
    uint256 constant INITIAL_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, INITIAL_BALANCE);
    }

    function testDemo() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testContractOwner() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersion() public view {
        if (block.chainid == 11155111) {
            assertEq(fundMe.getVersion(), 4);
        } else if (block.chainid == 1) {
            assertEq(fundMe.getVersion(), 6);
        }
    }

    function testEnoughEthToFund() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testAddressToAmountFundedAccurate() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAmountToAddressFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testFunderAddressAccurate() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        address funder = fundMe.getFunders(0);
        assertEq(funder, USER);
        console.log(USER);
    }

    modifier fund() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testOnlyOwnerCanWithraw() public fund {
        vm.prank(USER);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawIntoSingleWallet() public fund {
        //Arrange
        uint256 ownerBalanceBefore = fundMe.getOwner().balance;
        uint256 fundMeBalanceBefore = address(fundMe).balance;

        //Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            ownerBalanceBefore + fundMeBalanceBefore,
            fundMe.getOwner().balance
        );
    }

    function testWithdrawalFromMultipleFunders() public {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 startingNumber = 1;

        for (uint160 i = startingNumber; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 ownerBalanceBefore = fundMe.getOwner().balance;
        uint256 fundMeBalanceBefore = address(fundMe).balance;

        //Act
        vm.txGasPrice(GAS_PRICE);
        vm.startPrank(fundMe.getOwner());
        uint256 gasStart = gasleft();
        console.log(gasStart);
        fundMe.withdraw();
        uint256 gasEnd = gasleft();
        console.log(gasEnd);
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        vm.stopPrank();
        console.log("Gas used: %d", gasUsed);
        console.log("Gas price: %d", tx.gasprice);

        //Assert
        assert(address(fundMe).balance == 0);
        assert(
            ownerBalanceBefore + fundMeBalanceBefore ==
                fundMe.getOwner().balance
        );
    }

    function testWithdrawalFromMultipleFundersCheaper() public {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 startingNumber = 1;

        for (uint160 i = startingNumber; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 ownerBalanceBefore = fundMe.getOwner().balance;
        uint256 fundMeBalanceBefore = address(fundMe).balance;

        //Act
        vm.txGasPrice(GAS_PRICE);
        vm.startPrank(fundMe.getOwner());
        uint256 gasStart = gasleft();
        console.log(gasStart);
        fundMe.withdrawCheaper();
        uint256 gasEnd = gasleft();
        console.log(gasEnd);
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        vm.stopPrank();
        console.log("Gas used: %d", gasUsed);
        console.log("Gas price: %d", tx.gasprice);

        //Assert
        assert(address(fundMe).balance == 0);
        assert(
            ownerBalanceBefore + fundMeBalanceBefore ==
                fundMe.getOwner().balance
        );
    }
}
