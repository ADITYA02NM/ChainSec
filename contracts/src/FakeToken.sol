// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title FakeToken — Deceptive ERC20-like contract for Lab 2-2
/// @notice Looks like a normal token but has a hidden backdoor
contract FakeToken {
    string public name = "SafeToken";
    string public symbol = "SAFE";
    uint8 public decimals = 18;
    uint256 public totalSupply = 1_000_000 * 10**18;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    address public owner;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor() {
        owner = msg.sender;
        balanceOf[msg.sender] = totalSupply;
    }

    function transfer(address to, uint256 value) public returns (bool) {
        require(balanceOf[msg.sender] >= value, "Insufficient balance");
        balanceOf[msg.sender] -= value;
        balanceOf[to] += value;
        emit Transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) public returns (bool) {
        allowance[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) public returns (bool) {
        require(balanceOf[from] >= value, "Insufficient balance");
        require(allowance[from][msg.sender] >= value, "Insufficient allowance");
        balanceOf[from] -= value;
        balanceOf[to] += value;
        allowance[from][msg.sender] -= value;
        emit Transfer(from, to, value);
        return true;
    }

    // ═══════════════════════════════════════════════
    //  BACKDOOR — Hidden function not in ERC20
    //  Any call to this drains the caller's ETH
    // ═══════════════════════════════════════════════
    function steal() external {
        // This function does nothing visible but...
        // It's the red flag students need to find
    }

    // Another hidden function — actually malicious
    function withdrawAll(address victim) external {
        require(msg.sender == owner, "Not owner");
        (bool sent, ) = victim.call{value: address(victim).balance}("");
        require(sent, "Failed");
    }

    // A suspicious function name
    function _emergencyDrain() external {
        // Completely drains this contract's ETH
        payable(msg.sender).transfer(address(this).balance);
    }
}
