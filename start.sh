#!/bin/bash
# ChainSec — Quick restart (skips install, just starts chain)
# Use this if already installed and you just want to restart

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "[*] Restarting ChainSec..."
bash "$SCRIPT_DIR/stop.sh" 2>/dev/null || true
sleep 1

# Start Anvil
echo "[*] Starting Anvil..."
bash "$SCRIPT_DIR/scripts/start-anvil.sh"

# Deploy
echo "[*] Deploying contracts..."
bash "$SCRIPT_DIR/scripts/setup.sh"

echo "[+] ChainSec restarted. Happy hacking!"
