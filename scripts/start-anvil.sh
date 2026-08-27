#!/bin/bash
# ChainSec — Start Anvil blockchain node
# Runs in background, waits for readiness

set -e

ANVIL_HOST="0.0.0.0"
ANVIL_PORT="8545"
MNEMONIC="test test test test test test test test test test test junk"

echo "[*] Starting Anvil on ${ANVIL_HOST}:${ANVIL_PORT}..."

anvil \
  --host "$ANVIL_HOST" \
  --port "$ANVIL_PORT" \
  --accounts 20 \
  --balance 10000 \
  --chain-id 1337 \
  --mnemonic "$MNEMONIC" \
  &

ANVIL_PID=$!
echo "$ANVIL_PID" > /tmp/chainsec-anvil.pid

# Wait for Anvil to be ready
echo "[*] Waiting for Anvil to start..."
for i in $(seq 1 30); do
  if cast block-number --rpc-url http://localhost:8545 >/dev/null 2>&1; then
    echo "[+] Anvil is ready (PID: $ANVIL_PID, block: $(cast block-number --rpc-url http://localhost:8545))"
    exit 0
  fi
  sleep 1
done

echo "[-] Anvil failed to start within 30 seconds"
exit 1
