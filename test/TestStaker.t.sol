// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {ExampleExternalContract} from "src/ExampleExternalContract.sol";
import {Staker} from "src/Staker.sol";
import "forge-std/Test.sol";

contract TestStaker is Test {
    Staker staker;
    ExampleExternalContract exampleExternalContract;

    address public USER = makeAddr("user");
    uint256 public timeDeadLine = block.timestamp + 1 hours;

    function setUp() external {
        exampleExternalContract = new ExampleExternalContract();
        staker = new Staker(address(exampleExternalContract));
    }
    



    ///////////////////////
    // Stake Function
    ///////////////////////
    function testIfStakeWorks() external {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 5 ether}();
        assertEq(staker.balances(USER), 5 ether);
        vm.stopPrank();
    }

    function testIfMinThresholdReverts() external {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        vm.expectRevert(Staker.Staker__NotEnoughEthSent.selector);
        staker.stake{value: 1 ether}();
        vm.stopPrank();
    }

    function testIfStakeEmitsEvent() external {
        vm.prank(USER);
        vm.deal(USER, 10 ether);
        vm.expectEmit(true, true, false, false);
        // emit Stake(USER, 5 ether);
        // staker.stake{value: 5 ether}();
        emit Staker.Stake(USER, 5 ether);
        staker.stake{value: 5 ether}();
    }

    function testIfBalanceOfTheOwnerGetsUpdated() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 4 ether}();
        assertEq(staker.balances(USER), 4 ether);
        staker.stake{value: 3 ether}();
        assertEq(staker.balances(USER), 7 ether);
        vm.stopPrank();
    }

    ///////////////////////
    // Execute Function
    ///////////////////////
    function testIfExecutionWorks() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 4 ether} ();
        vm.warp(timeDeadLine + 1);
        staker.execute();
        assertTrue(exampleExternalContract.completed());
        vm.stopPrank();
    }

    function testIfCompleteWorks() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 5 ether} ();
        vm.warp(timeDeadLine + 1);
        staker.execute();
        assertTrue(exampleExternalContract.completed());
        vm.stopPrank();
    }

    function testIfExecuteRevertsIfDeadlineNotReached() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 5 ether} ();
        vm.expectRevert(Staker.Staker__DeadlineNotReached.selector);
        staker.execute();
        vm.stopPrank();
    }

    function testIfExecuteRevertsIfNotEnoughInTheAccount() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 3 ether} ();
        vm.warp(timeDeadLine + 1);
        vm.expectRevert(Staker.Staker__NotEnoughInTheAccount.selector);
        staker.execute();
        vm.stopPrank();
    }

    ///////////////////////
    // canWithdraw Function
    ///////////////////////
    function testCanWithdrawReturnsTrue() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 2 ether} ();
        vm.warp(timeDeadLine + 1);
        bool canWithdraw = staker.canWithdraw();
        assertTrue(canWithdraw);
        vm.stopPrank();
    }
    function testCanWithdrawReturnsFalse() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 5 ether} ();
        vm.warp(timeDeadLine + 1);
        bool canWithdraw = staker.canWithdraw();
        assertFalse(canWithdraw);
        vm.stopPrank();
    }



    ///////////////////////
    // withdraw Function
    ///////////////////////
    // function testIfWithdrawWorks() public {
    //     vm.startPrank(USER);
    //     vm.deal(USER, 10 ether);
    //     staker.stake{value: 2 ether} ();
    //     vm.warp(timeDeadLine + 1);
    //     uint256 initialBalance = USER.balance;
    //     staker.withdraw();
    //     uint256 finalBalance = USER.balance;
    //     assertEq(finalBalance, initialBalance + 2 ether);
    //     vm.stopPrank();
    // }

    function testIfWithdrawRevertsIfThresholdMet() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 5 ether} ();
        vm.warp(timeDeadLine + 1);
        vm.expectRevert(Staker.Staker__WithdrawMetTheTwoThreshold.selector);
        staker.withdraw();
        vm.stopPrank();
    }

    ///////////////////////
    // timeLeft Function
    ///////////////////////
    function testIfTimeLeftWorks() public {
        uint256 currentTime = block.timestamp;
        uint256 expectedTimeLeft = timeDeadLine - currentTime;
        uint256 timeLeft = staker.timeLeft();
        assertEq(timeLeft, expectedTimeLeft);
    }

    ////////////////////////
    // Getter Functions
    ////////////////////////
    function testIfBalancesGetterWorks() public {
        vm.startPrank(USER);
        vm.deal(USER, 10 ether);
        staker.stake{value: 4 ether} ();
        uint256 balance = staker.balances(USER);
        assertEq(balance, 4 ether);
        vm.stopPrank(); 
    }

    function testIfDeadLineGetterWorks() public {
        uint256 deadLine = staker.deadLine();
        assertEq(deadLine, timeDeadLine);
    }

    
}