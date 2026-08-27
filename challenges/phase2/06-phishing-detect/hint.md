# Lab 2-2: Phishing Detection

## Challenge
A suspicious token contract has been deployed on the chain. Can you find its backdoor?

## Your Task
Analyze the FakeToken contract, identify the malicious functions, then call `getFlag(5)`.

## What You Know
- There's a token contract deployed alongside ChainSetup
- Its address is stored in ChainSetup: `fakeTokenAddress()`
- It looks like a normal ERC20 but has hidden functions
- Flag index: 5

## Tools
```bash
cast call
cast code
forge inspect
python3
```

## Approach
1. Get the FakeToken address from ChainSetup
2. Pull its bytecode with `cast code`
3. Use `forge inspect` or decompile to find all functions
4. Compare against standard ERC20 — find functions that shouldn't be there
5. Identify the backdoor

## Commands to Try
```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)

# Get FakeToken address
cast call $CONTRACT "fakeTokenAddress()" --rpc-url http://localhost:8545

# Pull bytecode
cast code <FAKE_TOKEN_ADDRESS> --rpc-url http://localhost:8545

# Try to decompile or inspect
forge inspect FakeToken abi 2>/dev/null
forge inspect FakeToken methods 2>/dev/null

# Check function signatures
cast sig "steal()"
cast sig "withdrawAll(address)"
cast sig "_emergencyDrain()"
```
