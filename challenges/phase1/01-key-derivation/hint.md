# Lab 1-1: Key Derivation

## Challenge
The chain has 20 pre-funded accounts, each with 10,000 ETH. One of them holds the first flag.

## Your Task
Find Account #4's private key using the HD wallet mnemonic, then retrieve the flag from the ChainSetup contract.

## What You Know
- Mnemonic: `test test test test test test test test test test test junk`
- HD Path: `m/44'/60'/0'/0`
- ChainSetup contract address: check `/tmp/chainsec_address.txt`
- Flag index: 0

## Tools
```bash
cast wallet derive-address
cast balance
cast call
```

## Approach
Think HD wallets. Each account number derives a different key from the same mnemonic. You need to find account number 4 and use its private key to prove ownership, then call `getFlag(0)`.

## Commands to Try
```bash
# Derive an address
cast wallet derive-address "test test test test test test test test test test test junk" \
  --accounts-path "m/44'/60'/0'/0" --account 4

# Check its balance
cast balance <ADDRESS> --rpc-url http://localhost:8545
```
