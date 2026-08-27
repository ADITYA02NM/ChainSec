# Lab 3-2: Access Control Bypass

## Challenge
The Vault in ChainSetup restricts withdrawals to authorized users. But there's a flaw.

## Your Task
Find the logic flaw in the authorization check, extract funds you shouldn't access, then call `getFlag(8)`.

## What You Know
- Only `admin` and `authorized` addresses can withdraw
- The `vaultWithdraw()` function has a logic error
- You are NOT the admin and NOT authorized
- Flag index: 8

## Tools
```bash
cast call
cast send
forge inspect
Solidity
```

## Approach
1. Read the `vaultWithdraw()` function carefully
2. The authorization check uses `||` (OR) with multiple conditions
3. One condition doesn't do what the developer intended
4. Think about what happens when `authorized[address(0)]` is checked
5. The flaw allows anyone to withdraw under certain conditions

## Commands to Try
```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)

# Read the authorization logic
cast call $CONTRACT "admin()" --rpc-url http://localhost:8545
cast call $CONTRACT "authorized(address)" <YOUR_ADDRESS> --rpc-url http://localhost:8545
cast call $CONTRACT "vaultBalanceOf(address)" <YOUR_ADDRESS> --rpc-url http://localhost:8545

# Check total vault balance
cast call $CONTRACT "totalBalance()" --rpc-url http://localhost:8545

# Try to inspect the contract
cast code $CONTRACT --rpc-url http://localhost:8545
```
