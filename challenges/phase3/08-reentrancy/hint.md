# Lab 3-1: Reentrancy Attack

## Challenge
The VulnerableBank in ChainSetup has a critical bug. Can you exploit it?

## Your Task
Write an attacker contract that drains more ETH than you deposit using reentrancy, then call `getFlag(7)`.

## What You Know
- `bankDeposit()` lets you deposit ETH
- `bankWithdraw(amount)` sends ETH before updating your balance
- The contract has a `receive()` callback vulnerability
- Flag index: 7

## Tools
```bash
forge create
forge script
cast send
Solidity
```

## Approach
1. Understand the reentrancy pattern: `withdraw()` calls `msg.sender.call{value}()` BEFORE updating `bankBalances[msg.sender]`
2. Write an attacker contract with a `receive()` function that calls `withdraw()` again
3. Deploy the attacker, deposit once, then call `withdraw()` — the `receive()` callback re-enters
4. Drain the bank

## Commands to Try
```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)

# Check bank balance
cast call $CONTRACT "bankBalanceOf(address)" <YOUR_ADDRESS> --rpc-url http://localhost:8545

# Deploy attacker (write attacker contract first)
forge create src/Attacker.sol:Attacker --constructor-args $CONTRACT \
  --rpc-url http://localhost:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```
