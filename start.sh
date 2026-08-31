#!/bin/bash
# ChainSec — Quick restart (stops node, starts fresh, redeploys)
# Use this if already installed and you just want to restart

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "[*] Restarting ChainSec..."
bash "$SCRIPT_DIR/stop.sh" 2>/dev/null || true
sleep 2

# Start Hardhat node
echo "[*] Starting Hardhat node..."
npx hardhat node &>/tmp/chainsec-node.log &
HARDHAT_PID=$!
echo "$HARDHAT_PID" > /tmp/chainsec-pid.txt

for i in $(seq 1 30); do
  if curl -s http://127.0.0.1:8545 -X POST \
    -H "Content-Type: application/json" \
    -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    2>/dev/null | grep -q "result"; then
    echo "[+] Hardhat node ready (PID: $HARDHAT_PID)"
    break
  fi
  sleep 1
done

# Deploy
echo "[*] Deploying contracts..."
npx hardhat run scripts/deploy.js --network local 2>&1 | tee /tmp/chainsec-deploy.log

echo "[+] ChainSec restarted. Happy hacking!"
