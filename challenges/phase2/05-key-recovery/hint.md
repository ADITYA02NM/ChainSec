# Lab 2-1: Private Key Recovery

## Challenge
A developer accidentally leaked a hash on-chain. Can you crack it and recover the secret?

## Your Task
Find the leaked hash, crack it to get the preimage, then call `getFlag(4)`.

## What You Know
- A transaction on the chain contains a keccak256 hash as its data
- The preimage is a common security-related phrase
- Try dictionary attacks with common words
- Flag index: 4

## Tools
```bash
cast tx
cast keccak
python3
```

## Approach
1. Find the transaction with a suspicious hash in its data
2. The hash is keccak256 of a simple English phrase
3. Build a wordlist of common security/blockchain terms
4. Hash each word and compare to the target hash
5. Once cracked, use the answer to retrieve the flag

## Commands to Try
```bash
# Find suspicious tx
cast block latest --rpc-url http://localhost:8545 --json | jq '.transactions'

# Check the data (should be a 32-byte hash)
cast tx <TX_HASH> --rpc-url http://localhost:8545 --json | jq '.input'

# Hash a test word
cast keccak "test"

# Python brute force
python3 -c "
import hashlib
target = '0x...'  # the hash from the tx
words = ['password', 'secret', 'private', 'key', 'recovery', ...]
for w in words:
    h = '0x' + hashlib.sha3_256(w.encode()).hexdigest()
    if h == target:
        print(f'Found: {w}')
"
```
