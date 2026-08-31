#!/bin/bash
# ChainSec — Stop Hardhat node

if [ -f /tmp/chainsec-pid.txt ]; then
  PID=$(cat /tmp/chainsec-pid.txt)
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID" 2>/dev/null
    echo "[+] Hardhat node stopped (PID: $PID)"
  else
    echo "[*] Hardhat node was not running (stale PID)"
  fi
  rm -f /tmp/chainsec-pid.txt
fi

# Also kill any hardhat node on port 8545
PID=$(lsof -ti:8545 2>/dev/null || true)
if [ -n "$PID" ]; then
  kill "$PID" 2>/dev/null
  echo "[+] Killed process on port 8545 (PID: $PID)"
fi

# Clean up temp files
rm -f /tmp/chainsec-node.log /tmp/chainsec-deploy.log
