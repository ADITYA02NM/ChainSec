# ChainSec — Full Setup Guide

Step-by-step guide to get the blockchain CTF lab running.

---

## Prerequisites

| Requirement | Minimum | Recommended |
|-------------|---------|-------------|
| OS | Debian 13 / Ubuntu 22+ | Any recent Debian/Ubuntu |
| Disk | 20 GB | 30 GB+ |
| RAM | 4 GB | 8 GB |
| Network | Internet (first run only) | — |

### Quick Check

```bash
df -h /         # Needs 20GB+ free
free -h         # Needs 4GB+ RAM
```

---

## Phase 1 — System Packages

```bash
sudo apt update && sudo apt install -y \
  build-essential curl wget git \
  python3 python3-pip python3-venv \
  nmap netcat-traditional socat jq
```

---

## Phase 2 — Node.js 20+

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node --version  # Should show v20.x+
npm --version   # Should show 10.x+
```

---

## Phase 3 — Foundry (cast, forge)

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc        # IMPORTANT — adds foundry to PATH
foundryup               # Installs forge, cast, anvil, chisel
```

If `forge` is not found after `foundryup`:

```bash
echo 'export PATH="$HOME/.config/.foundry/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

**Verify:**

```bash
forge --version
cast --version
```

---

## Phase 4 — Security Analysis Tools (Optional)

### Slither (Static Analyzer)

```bash
pip3 install --break-system-packages slither-analyzer
slither --version
```

### Echidna (Fuzzer)

```bash
wget -q https://github.com/crytic/echidna/releases/latest/download/echidna -O /tmp/echidna
chmod +x /tmp/echidna && sudo mv /tmp/echidna /usr/local/bin/echidna
echidna --version
```

> **Debian 13 note:** Every `pip3 install` needs `--break-system-packages` (PEP 668).

---

## Phase 5 — Clone & Install

```bash
git clone https://github.com/ADITYA02NM/ChainSec.git
cd ChainSec
chmod +x run.sh start.sh stop.sh status.sh
npm install
```

---

## Phase 6 — Start the Lab

```bash
./run.sh
```

This will:
1. Check prerequisites (npx, cast)
2. Install npm dependencies
3. Compile Solidity contracts
4. Start Hardhat node (localhost:8545)
5. Deploy all 5 contracts
6. Fund Reentrancy with 100 ETH
7. Print contract addresses

**Verify it's running:**

```bash
./status.sh
# Or manually:
cast call <CONTRACT_ADDRESS> "getFlag(uint256)(string)" 0 --rpc-url http://localhost:8545
# Should return a FLAG{...} string
```

---

## Quick Reference

| Command | Action |
|---------|--------|
| `./run.sh` | Full start (compile + deploy) |
| `./start.sh` | Quick restart |
| `./stop.sh` | Stop Hardhat node |
| `./status.sh` | Health check |
| `cat task.txt` | View all 10 challenges |
| `cat solve.md` | Full walkthrough |

---

## Troubleshooting

### "pip3 install" fails with "externally-managed-environment"

Debian 13 enforces PEP 668. Always use:

```bash
pip3 install --break-system-packages <package>
```

### "forge: command not found" after install

Foundry installs to `~/.config/.foundry/bin` which may not be in your PATH:

```bash
echo 'export PATH="$HOME/.config/.foundry/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Port 8545 already in use

```bash
# Kill any existing process on port 8545
lsof -ti:8545 | xargs kill -9 2>/dev/null
sleep 2
./run.sh
```

### Contracts fail to compile

```bash
rm -rf node_modules artifacts cache
npm install
npx hardhat compile
```

### "Insufficient funds for gas" during deploy

Account #0 may be low after many txs. Restart fresh:

```bash
./stop.sh
sleep 2
./run.sh
```

---

## After Reboot

Hardhat runs in-memory — all state is lost on reboot. To restart:

```bash
cd ~/ChainSec
./run.sh
```

---

*For learning and CTF purposes only. Never use test keys on mainnet.*
