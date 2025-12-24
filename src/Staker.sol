// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {ExampleExternalContract} from "src/ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;

    error Staker__NotEnoughEthSent();
    error Staker__DeadlineNotReached();
    error Staker__NotEnoughInTheAccount();
    error Staker__WithdrawMetTheTwoThreshold();

    mapping (address => uint256) public balances; // This helps track the balances of the people in the address

    uint256 public constant MIN_THRESHOLD = 3 ether;  // This is the Minimum amouunt of ETH needed to  be sent
    uint256 public deadLine = block.timestamp +  1 hours; // This is the deadline for the staking - Starts from 0 seconds to 1 hour

    address public immutable i_owner = msg.sender; // The  owner if the contract 

    // address[] public Stakers; // Tracks everyone that has staked in the contract 
    event Stake(address indexed stakee, uint256 indexed amountStaked);

    constructor(address exampleExternalContractAddress) {
        i_owner = msg.sender;
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
    }

    function stake() public payable {
        if (msg.value < MIN_THRESHOLD) {
            revert Staker__NotEnoughEthSent();
        }
        balances[msg.sender] += msg.value;
        emit Stake(msg.sender, msg.value);
    }

    function execute() public {
        if (block.timestamp < deadLine) {
            revert Staker__DeadlineNotReached();
        }
        // Logic for what happens when the deadline is reached
        uint256 contractBalance = address(this).balance;
        if (contractBalance >= MIN_THRESHOLD) {
            exampleExternalContract.complete{value: contractBalance}();
        } else {
            revert Staker__NotEnoughInTheAccount();
        }
    }

    function canWithdraw() public view returns (bool) {
        if (block.timestamp >= deadLine && address(this).balance < MIN_THRESHOLD) {
            return true;
        } else {
            return false;
        }
    }
    
    // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
    function withdraw() public {
        if (!canWithdraw()) {
            revert Staker__WithdrawMetTheTwoThreshold();
        }
        uint256 userBalance = balances[msg.sender];
        require(userBalance > 0, "You have no balance to withdraw");
        balances[msg.sender] = 0;
        payable(msg.sender).transfer(userBalance);
    }
    
    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadLine) {
            return 0;
        } else {
            return deadLine - block.timestamp;
        }
    }

    receive() external payable{
        stake();
    }
    


    ////////////////////////
    // Getter Functions //
    ////////////////////////
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
    function getDeadline() public view returns (uint256) {
        return deadLine;
    }
    function getOwner() public view returns (address) {
        return i_owner;
    }
    function getMinThreshold() public pure returns (uint256) {
        return MIN_THRESHOLD;
    }
}