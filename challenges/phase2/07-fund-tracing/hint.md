# Lab 2-3: Fund Tracing

## Challenge
10 ETH was sent from Account #0 through a chain of wallets. Trace the full path.

## Your Task
Follow 10 ETH through 5 hops, find the final destination, then call `getFlag(6)`.

## What You Know
- 10 ETH left Account #0 and passed through multiple wallets
- Each wallet forwarded its full received amount to the next
- The trail is 5 transactions deep
- Flag index: 6

## Tools
```bash
cast block
cast tx
cast balance
python3
```

## Approach
1. Find the first transaction sending 10 ETH from Account #0
2. The recipient is the next hop
3. Find all transactions from that recipient
4. Repeat until you find the wallet that doesn't send it forward
5. That wallet is the end — call `getFlag(6)`

## Commands to Try
```bash
# Start from Account #0
cast tx <FIRST_TX_HASH> --rpc-url http://localhost:8545 --json

# Check recipient's outgoing transactions
cast block <BLOCK> --rpc-url http://localhost:8545 --json | jq '.transactions[] | select(.from == "<RECIPIENT>")'

# Or use Python to trace automatically
python3 -c "
from web3 import Web3
w3 = Web3(Web3.HTTPProvider('http://localhost:8545'))
# Build your tracing script here
"
```
