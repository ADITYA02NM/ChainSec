# Lab 1-4: Contract Reader

## Challenge
The ChainSetup contract stores more than meets the eye. Can you read its hidden state?

## Your Task
Find the secret value set during deployment, then call `getFlag(3)`.

## What You Know
- ChainSetup has multiple public state variables
- One value was set in the constructor and never changed
- You need to find it by reading the right storage slot
- Flag index: 3

## Tools
```bash
cast call
cast storage
cast logs
```

## Approach
1. Check all public variables on the contract
2. Look at constructor-deployed values
3. Use `cast storage` to read raw storage slots
4. The hidden value is stored in a specific slot

## Commands to Try
```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)

# Read public variables
cast call $CONTRACT "storedValue()" --rpc-url http://localhost:8545
cast call $CONTRACT "hiddenValue()" --rpc-url http://localhost:8545
cast call $CONTRACT "owner()" --rpc-url http://localhost:8545

# Read raw storage
cast storage $CONTRACT 0 --rpc-url http://localhost:8545  # slot 0
cast storage $CONTRACT 1 --rpc-url http://localhost:8545  # slot 1
```
