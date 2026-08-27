# ChainSec — Friend's PC Setup Guide

## Prerequisites
- Debian 13 (or any Linux with bash)
- Internet connection (first run only)

## 1. Install Foundry

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc
foundryup
```

## 2. Clone & Run

```bash
git clone https://github.com/ADITYA02NM/ChainSec.git
cd ChainSec
chmod +x run.sh start.sh stop.sh status.sh
./run.sh
```

That's it. `run.sh` handles everything:
- Checks for `cast`, `anvil`, `forge`
- Installs forge-std dependency
- Compiles Solidity contracts
- Starts Anvil blockchain (localhost:8545)
- Deploys contracts + seeds all 10 CTF flags

## 3. Verify

```bash
./status.sh
```

## 4. Start Hacking

```bash
cat task.txt
```

## Commands

| Command | Action |
|---------|--------|
| `./run.sh` | Full start (install + deploy) |
| `./start.sh` | Quick restart (no reinstall) |
| `./stop.sh` | Stop blockchain |
| `./status.sh` | Health check |

## Challenge Overview

### Phase 1 — On-Chain Basics (⭐)
1. Key Derivation
2. Transaction Forensics
3. Gas Optimization
4. Contract Reading

### Phase 2 — Security Analysis (⭐⭐)
5. Key Recovery
6. Phishing Detection
7. Fund Tracing

### Phase 3 — Exploitation (⭐⭐⭐)
8. Reentrancy Attack
9. Access Control Bypass
10. Flash Loan Attack
