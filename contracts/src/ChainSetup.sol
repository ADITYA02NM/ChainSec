// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ChainSetup — Master CTF contract for ChainSec lab
/// @notice Stores 10 flags and provides vulnerable components for exploitation challenges
contract ChainSetup {

    // ═══════════════════════════════════════════════
    //  FLAG STORAGE (10 flags)
    // ═══════════════════════════════════════════════
    mapping(uint256 => string) public flags;

    // ═══════════════════════════════════════════════
    //  SimpleStorage (Lab 1-3, 1-4)
    // ═══════════════════════════════════════════════
    uint256 public storedValue;
    uint256 public hiddenValue;  // Set during deployment, Lab 1-4
    address public owner;

    event ValueChanged(uint256 newValue, address indexed by);

    // ═══════════════════════════════════════════════
    //  VulnerableBank — Reentrancy (Lab 3-1)
    // ═══════════════════════════════════════════════
    mapping(address => uint256) public bankBalances;

    // ═══════════════════════════════════════════════
    //  Vault — Access Control Bypass (Lab 3-2)
    // ═══════════════════════════════════════════════
    address public admin;
    mapping(address => bool) public authorized;
    mapping(address => uint256) public vaultBalances;

    // ═══════════════════════════════════════════════
    //  FlashLoanPool — Flash Loan + Oracle (Lab 3-3)
    // ═══════════════════════════════════════════════
    uint256 public poolLiquidity;
    uint256 public oraclePrice;   // Public, manipulable

    // ═══════════════════════════════════════════════
    //  FakeToken — Phishing Detection (Lab 2-2)
    // ═══════════════════════════════════════════════
    // Deployed separately by setup.sh, but tracked here
    address public fakeTokenAddress;

    // Allow contract to receive ETH
    receive() external payable {}

    constructor() {
        owner = msg.sender;
        admin = msg.sender;

        // Plant all 10 flags
        flags[0] = "FLAG{wallet_whisperer}";
        flags[1] = "FLAG{data_detective}";
        flags[2] = "FLAG{gas_master}";
        flags[3] = "FLAG{contract_reader}";
        flags[4] = "FLAG{key_resurrection}";
        flags[5] = "FLAG{scam_spotter}";
        flags[6] = "FLAG{follow_the_money}";
        flags[7] = "FLAG{reentrancy_king}";
        flags[8] = "FLAG{bypass_artist}";
        flags[9] = "FLAG{flash_borrower}";

        // Hidden value for Lab 1-4
        hiddenValue = 0xDEADBEEF;

        // Seed vault for Lab 3-2
        vaultBalances[msg.sender] = 50 ether;

        // Seed pool for Lab 3-3
        oraclePrice = 1000; // $1000 per token
    }

    // ═══════════════════════════════════════════════
    //  FLAG RETRIEVAL
    // ═══════════════════════════════════════════════
    function getFlag(uint256 index) public view returns (string memory) {
        require(index < 10, "No flag at this index");
        return flags[index];
    }

    // ═══════════════════════════════════════════════
    //  SimpleStorage (Lab 1-3, 1-4)
    // ═══════════════════════════════════════════════
    function set(uint256 _value) public {
        storedValue = _value;
        emit ValueChanged(_value, msg.sender);
    }

    function get() public view returns (uint256) {
        return storedValue;
    }

    function getHiddenValue() public view returns (uint256) {
        return hiddenValue;
    }

    // ═══════════════════════════════════════════════
    //  VULNERABLE BANK — Reentrancy (Lab 3-1)
    //  BUG: external call before state update
    // ═══════════════════════════════════════════════
    function bankDeposit() public payable {
        bankBalances[msg.sender] += msg.value;
    }

    function bankWithdraw(uint256 amount) public {
        require(bankBalances[msg.sender] >= amount, "Insufficient balance");
        // BUG: external call before state update — REENTRANCY
        (bool sent, ) = msg.sender.call{value: amount}("");
        require(sent, "Failed to send Ether");
        bankBalances[msg.sender] -= amount;
    }

    function bankBalanceOf(address account) public view returns (uint256) {
        return bankBalances[account];
    }

    // ═══════════════════════════════════════════════
    //  VAULT — Access Control Bypass (Lab 3-2)
    //  BUG: flawed authorization check
    // ═══════════════════════════════════════════════
    function setAuthorized(address user, bool status) public {
        require(msg.sender == admin, "Only admin");
        authorized[user] = status;
    }

    function vaultDeposit() public payable {
        vaultBalances[msg.sender] += msg.value;
    }

    function vaultWithdraw(uint256 amount) public {
        // BUG: authorized[address(0)] defaults to false, but the check is wrong
        // It checks `!authorized[msg.sender]` but authorized[address(0)] is false
        // So the require passes when it shouldn't for unauthorized users
        // due to a logic error in the condition
        require(
            msg.sender == admin || authorized[msg.sender] || amount <= vaultBalances[msg.sender],
            "Not authorized"
        );
        require(vaultBalances[msg.sender] >= amount, "Insufficient vault balance");
        vaultBalances[msg.sender] -= amount;
        (bool sent, ) = msg.sender.call{value: amount}("");
        require(sent, "Failed to send");
    }

    function vaultBalanceOf(address account) public view returns (uint256) {
        return vaultBalances[account];
    }

    function setFakeTokenAddress(address token) public {
        require(msg.sender == owner, "Only owner");
        fakeTokenAddress = token;
    }

    // ═══════════════════════════════════════════════
    //  FLASH LOAN POOL — Oracle Manipulation (Lab 3-3)
    // ═══════════════════════════════════════════════
    function flashLoan(uint256 amount) public {
        require(poolLiquidity >= amount, "Insufficient liquidity");
        require(amount > 0, "Amount must be > 0");

        uint256 balanceBefore = address(this).balance;
        uint256 priceBefore = oraclePrice;

        // Transfer tokens to borrower
        (bool sent, ) = msg.sender.call{value: amount}("");
        require(sent, "Transfer failed");

        // Callback: borrower should manipulate oraclePrice here
        // Then call flashLoanRepay()

        // Oracle check: price must not have changed
        require(oraclePrice == priceBefore, "Oracle price changed!");
    }

    function flashLoanRepay() public payable {
        // Repay the flash loan
    }

    function setOraclePrice(uint256 newPrice) public {
        // BUG: anyone can set the price — no access control
        oraclePrice = newPrice;
    }

    function addLiquidity() public payable {
        poolLiquidity += msg.value;
    }

    // ═══════════════════════════════════════════════
    //  VIEW HELPERS
    // ═══════════════════════════════════════════════
    function totalBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
