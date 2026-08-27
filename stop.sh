#!/bin/bash
# ChainSec — Stop Anvil blockchain

if [ -f /tmp/chainsec-anvil.pid ]; then
  PID=$(cat /tmp/chainsec-anvil.pid)
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    echo "[+] Anvil stopped (PID: $PID)"
  else
    echo "[*] Anvil was not running (stale PID)"
  fi
  rm -f /tmp/chainsec-anvil.pid
else
  # Try to find and kill any anvil process on port 8545
  PID=$(lsof -ti:8545 2>/dev/null || true)
  if [ -n "$PID" ]; then
    kill "$PID"
    echo "[+] Anvil stopped (PID: $PID)"
  else
    echo "[*] Anvil was not running"
  fi
fi
