# Lab 1-2: Transaction Forensics

## Challenge
Someone sent a suspicious transaction on this chain. It hides a secret message in its calldata.

## Your Task
Find the suspicious transaction, decode the hidden message, then call `getFlag(1)`.

## What You Know
- The chain has several transactions — one is different
- Suspicious transactions use function selector `0x8d80ff0a`
- The hidden data is UTF-8 encoded text
- Flag index: 1

## Tools
```bash
cast block
cast tx
python3
```

## Approach
1. Scan recent blocks for transactions
2. Look for one with unusual calldata (selector `0x8d80ff0a`)
3. Extract the `input` data from that transaction
4. The data after the first 4 bytes (selector) is ABI-encoded UTF-8 text
5. Decode it with Python

## Commands to Try
```bash
# List recent blocks
cast block latest --rpc-url http://localhost:8545

# Get transactions from a block
cast block <NUMBER> --rpc-url http://localhost:8545 --json | jq '.transactions'

# Get full tx details
cast tx <TX_HASH> --rpc-url http://localhost:8545 --json | jq '.input'
```
