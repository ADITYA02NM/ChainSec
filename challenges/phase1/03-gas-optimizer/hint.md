# Lab 1-3: Gas Optimizer

## Challenge
Writing to the chain costs gas. Can you find the cheapest way to change `storedValue`?

## Your Task
Change `storedValue` to `42` using the least gas possible, then call `getFlag(2)`.

## What You Know
- ChainSetup has a `set(uint256)` function
- Normal `cast send` costs ~50,000+ gas
- There are cheaper ways to call functions
- Flag index: 2

## Tools
```bash
cast send
cast calldata
cast estimate
cast publish
```

## Approach
Think about how transactions work. You can:
1. Use `cast send` (most expensive)
2. Use raw calldata + `cast publish` (cheaper)
3. Construct a raw transaction manually (cheapest)

Compare gas usage between methods.

## Commands to Try
```bash
# Method 1: Normal send
cast send <CONTRACT> "set(uint256)" 42 \
  --rpc-url http://localhost:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
  --json | jq '.gasUsed'

# Method 2: Raw calldata
cast calldata "set(uint256)" 42
# Then use the calldata with cast publish
```
