#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ChainSec — Master Run Script
#  Starts Anvil blockchain + deploys all 10 CTF contracts
# ═══════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONTRACTS_DIR="$SCRIPT_DIR/contracts"
SCRIPTS_DIR="$SCRIPT_DIR/scripts"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║           🛡️  ChainSec — Blockchain CTF Lab         ║${NC}"
echo -e "${CYAN}║           10 Challenges · 3 Phases · 10 Flags       ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""

# ─── Check prerequisites ───
echo -e "${YELLOW}[*] Checking prerequisites...${NC}"

if ! command -v cast &>/dev/null; then
  echo -e "${RED}[!] 'cast' not found. Run: curl -L https://foundry.paradigm.xyz | bash && foundryup${NC}"
  exit 1
fi

if ! command -v anvil &>/dev/null; then
  echo -e "${RED}[!] 'anvil' not found. Run: foundryup${NC}"
  exit 1
fi

if ! command -v forge &>/dev/null; then
  echo -e "${RED}[!] 'forge' not found. Run: foundryup${NC}"
  exit 1
fi

echo -e "${GREEN}[+] All prerequisites found${NC}"

# ─── Stop any existing Anvil ───
echo -e "${YELLOW}[*] Stopping any existing Anvil...${NC}"
bash "$SCRIPT_DIR/stop.sh" 2>/dev/null || true

# ─── Install forge dependencies ───
echo -e "${YELLOW}[*] Installing forge dependencies...${NC}"
cd "$CONTRACTS_DIR"
forge install foundry-rs/forge-std --no-commit 2>/dev/null || true

# ─── Build contracts ───
echo -e "${YELLOW}[*] Building contracts...${NC}"
forge build --contracts src/ChainSetup.sol 2>&1 | tail -3

# ─── Start Anvil ───
echo ""
echo -e "${YELLOW}[*] Starting Anvil blockchain...${NC}"
bash "$SCRIPTS_DIR/start-anvil.sh"

# ─── Deploy contracts + seed state ───
echo ""
echo -e "${YELLOW}[*] Deploying contracts and seeding CTF state...${NC}"
bash "$SCRIPTS_DIR/setup.sh"

# ─── Print connection info ───
CONTRACT_ADDR=$(cat /tmp/chainsec_address.txt 2>/dev/null || echo "unknown")

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              ChainSec is READY! 🚀                  ║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}║  RPC URL:    http://localhost:8545                   ║${NC}"
echo -e "${GREEN}║  Chain ID:   1337                                    ║${NC}"
echo -e "${GREEN}║  Contract:   ${CONTRACT_ADDR}  ║${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}║  Tools: cast, forge, python3, nmap, nc               ║${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}║  Stop:  ./stop.sh                                   ║${NC}"
echo -e "${GREEN}║  Start: ./start.sh                                  ║${NC}"
echo -e "${GREEN}║  Tasks: cat task.txt                                 ║${NC}"
echo -e "${GREEN}║                                                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${CYAN}Quick test:${NC}"
echo "  cast call $CONTRACT_ADDR \"getFlag(uint256)\" 0 --rpc-url http://localhost:8545"
echo ""
echo -e "${CYAN}Open new terminals and start hacking!${NC}"
echo ""
