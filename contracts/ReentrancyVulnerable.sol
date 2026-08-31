// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract ReentrancyVulnerable {
    mapping(address => uint256) public balances;
    uint256 public totalDeposits;
    mapping(uint256 => string) public flags;

    constructor() {
        flags[0] = "FLAG{reentrancy_king}";
        flags[1] = "FLAG{flash_drainer}";
    }

    function getFlag(uint256 _index) external view returns (string memory) {
        require(_index <= 1, "Invalid flag index");
        if (_index == 1) {
            require(address(this).balance == 0, "Contract not drained");
        }
        return flags[_index];
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
    }

    function withdraw(uint256 _amount) external {
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        (bool sent, ) = msg.sender.call{value: _amount}("");
        require(sent, "Failed to send Ether");
        balances[msg.sender] -= _amount;
        totalDeposits -= _amount;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    receive() external payable {}
}
