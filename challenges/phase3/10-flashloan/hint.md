# Lab 3-3: Flash Loan Exploit

## Challenge
The FlashLoanPool lets you borrow ETH for free — but only if the oracle price hasn't changed.

## Your Task
Write a contract that takes a flash loan, manipulates the oracle price within the same transaction, profit from it, then call `getFlag(9)`.

## What You Know
- `flashLoan(amount)` sends you ETH but checks `oraclePrice` after the callback
- `setOraclePrice(newPrice)` has NO access control — anyone can call it
- The oracle price is a public storage variable
- Flag index: 9

## Tools
```bash
forge create
forge script
Solidity
```

## Approach
1. The flash loan sends ETH, then checks `oraclePrice == priceBefore`
2. But `setOraclePrice()` is public — you can call it during the callback
3. Write a contract that: takes flash loan → changes oracle → repays → profit
4. The key is doing everything in ONE transaction

## Commands to Try
```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)

# Check pool state
cast call $CONTRACT "poolLiquidity()" --rpc-url http://localhost:8545
cast call $CONTRACT "oraclePrice()" --rpc-url http://localhost:8545
cast call $CONTRACT "totalBalance()" --rpc-url http://localhost:8545

# Try setting oracle price (no auth needed!)
cast send $CONTRACT "setOraclePrice(uint256)" 9999 \
  --rpc-url http://localhost:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```
