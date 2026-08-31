// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract OverflowVulnerable {
    mapping(address => uint8) public balances;
    uint8 public totalShares;
    uint256 public totalETH;
    mapping(address => bool) public claimed;
    bool public overflowTriggered;
    mapping(uint256 => string) public flags;

    constructor() {
        flags[0] = "FLAG{overflow_master}";
        flags[1] = "FLAG{integer_overflow}";
    }

    function getFlag(uint256 _index) external view returns (string memory) {
        require(_index <= 1, "Invalid flag index");
        if (_index == 1) {
            require(overflowTriggered, "No overflow triggered yet");
        }
        return flags[_index];
    }

    function mint(uint8 _shares) external payable {
        uint8 prev = totalShares;
        unchecked {
            totalShares += _shares;
        }
        if (totalShares < prev) {
            overflowTriggered = true;
        }
        balances[msg.sender] += _shares;
        totalETH += msg.value;
    }

    function claimRewards() external {
        require(!claimed[msg.sender], "Already claimed");
        claimed[msg.sender] = true;
        uint256 reward = (uint256(balances[msg.sender]) * totalETH) / uint256(totalShares);
        (bool sent, ) = msg.sender.call{value: reward}("");
        require(sent, "Failed to send");
    }
}
