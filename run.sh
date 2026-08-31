#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ChainSec — Master Run Script
#  Starts Hardhat node + deploys all 5 CTF contracts
# ═══════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║           ChainSec — Blockchain CTF Lab              ║${NC}"
echo -e "${CYAN}║           5 Contracts · 10 Flags · 3 Phases          ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""

# ─── Check prerequisites ───
echo -e "${YELLOW}[*] Checking prerequisites...${NC}"

if ! command -v npx &>/dev/null; then
  echo -e "${RED}[!] 'npx' not found. Install Node.js first: curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt install -y nodejs${NC}"
  exit 1
fi

if ! command -v cast &>/dev/null; then
  echo -e "${RED}[!] 'cast' not found. Run: curl -L https://foundry.paradigm.xyz | bash && foundryup${NC}"
  exit 1
fi

echo -e "${GREEN}[+] All prerequisites found${NC}"

# ─── Install npm dependencies ───
echo -e "${YELLOW}[*] Installing npm dependencies...${NC}"
npm install --silent 2>/dev/null || npm install

# ─── Stop any existing Hardhat node ───
echo -e "${YELLOW}[*] Stopping any existing Hardhat node...${NC}"
bash "$SCRIPT_DIR/stop.sh" 2>/dev/null || true

# ─── Compile contracts ───
echo -e "${YELLOW}[*] Compiling contracts...${NC}"
npx hardhat compile 2>&1 | tail -5

# ─── Start Hardhat node ───
echo ""
echo -e "${YELLOW}[*] Starting Hardhat node...${NC}"
npx hardhat node &>/tmp/chainsec-node.log &
HARDHAT_PID=$!
echo "$HARDHAT_PID" > /tmp/chainsec-pid.txt

# Wait for node to be ready
echo -e "${YELLOW}[*] Waiting for Hardhat node...${NC}"
for i in $(seq 1 30); do
  if curl -s http://127.0.0.1:8545 -X POST \
    -H "Content-Type: application/json" \
    -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    2>/dev/null | grep -q "result"; then
    echo -e "${GREEN}[+] Hardhat node ready (PID: $HARDHAT_PID)${NC}"
    break
  fi
  sleep 1
done

# ─── Deploy contracts ───
echo ""
echo -e "${YELLOW}[*] Deploying contracts...${NC}"
DEPLOY_OUTPUT=$(npx hardhat run scripts/deploy.js --network local 2>&1)
echo "$DEPLOY_OUTPUT"

# Parse contract addresses
echo "$DEPLOY_OUTPUT" > /tmp/chainsec-deploy.log

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              ChainSec is READY!                      ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}║  RPC URL:    http://localhost:8545                   ║${NC}"
echo -e "${GREEN}║  Chain ID:   31337                                   ║${NC}"
echo -e "${GREEN}║  Contracts:  5 deployed (see above)                  ║${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}║  Stop:  ./stop.sh                                   ║${NC}"
echo -e "${GREEN}║  Start: ./run.sh                                    ║${NC}"
echo -e "${GREEN}║  Tasks: cat task.txt                                 ║${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${CYAN}Open new terminals and start hacking!${NC}"
echo ""
