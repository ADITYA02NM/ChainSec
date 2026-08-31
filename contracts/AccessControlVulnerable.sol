// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AccessControlVulnerable {
    address public owner;
    bool public locked;
    mapping(address => uint256) public balances;
    mapping(uint256 => string) public flags;

    constructor() {
        owner = msg.sender;
        flags[0] = "FLAG{bypass_artist}";
        flags[1] = "FLAG{admin_abuse}";
    }

    function getFlag(uint256 _index) external view returns (string memory) {
        require(_index <= 1, "Invalid flag index");
        if (_index == 1) {
            require(msg.sender == owner, "Not owner");
        }
        return flags[_index];
    }

    function changeOwner(address _newOwner) external {
        owner = _newOwner;
    }

    function lockFunds() external payable {
        balances[msg.sender] += msg.value;
    }

    function unlockFunds(address _to) external {
        uint256 amount = balances[msg.sender];
        balances[msg.sender] = 0;
        (bool sent, ) = _to.call{value: amount}("");
        require(sent, "Failed to send Ether");
    }

    receive() external payable {}
}
