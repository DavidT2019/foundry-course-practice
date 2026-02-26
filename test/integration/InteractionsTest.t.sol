// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe;
    uint256 constant SEND_VALUE = 1e18;
    address USER = makeAddr("user");
    uint256 constant INITIAL_BALANCE = 10e18;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, INITIAL_BALANCE);
    }

    function testUserCanFundInteractions() public {
        FundFundMe fundFundMe = new FundFundMe();
        vm.startPrank(USER);
        vm.deal(USER, INITIAL_BALANCE);
        fundFundMe.fundFundMe(address(fundMe));

        WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
        withdrawFundMe.withdrawFundMe(address(fundMe));
        vm.stopPrank();
        assertEq(fundMe.getFunders(0), USER, "Funder should be the user");
        assertEq(
            fundMe.getWithdrawnAmount(),
            SEND_VALUE,
            "Withdrawn amount should be equal to the sent value"
        );
    }
}
