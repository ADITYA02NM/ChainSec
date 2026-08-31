# ChainSec

**Blockchain Security CTF Lab — 5 Contracts · 10 Flags · 3 Phases**

A hands-on blockchain security training lab. Boot the Hardhat chain, analyze 5 vulnerable contracts, exploit the bugs, capture the flags.

---

## Quick Start

```bash
git clone https://github.com/ADITYA02NM/ChainSec.git
cd ChainSec
chmod +x run.sh start.sh stop.sh status.sh
./run.sh
```

## Prerequisites

### System

```bash
# Debian 13 / Ubuntu
sudo apt update && sudo apt install -y \
  build-essential curl wget git \
  python3 python3-pip python3-venv \
  nmap netcat-traditional socat jq
```

### Node.js 20+

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

### Foundry (cast, forge)

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc
foundryup
```

### Security Tools (Optional)

```bash
# Slither — static analyzer
pip3 install --break-system-packages slither-analyzer

# Echidna — fuzzer
wget -q https://github.com/crytic/echidna/releases/latest/download/echidna -O /tmp/echidna
chmod +x /tmp/echidna && sudo mv /tmp/echidna /usr/local/bin/echidna
```

> **Debian 13 note:** Every `pip3 install` needs `--break-system-packages` (PEP 668).

## Architecture

```
ChainSec/
├── contracts/
│   ├── AccessControlVulnerable.sol   — Missing access control (Flag 1: become owner)
│   ├── OverflowVulnerable.sol        — uint8 overflow in unchecked block (Flag 1: trigger wrap)
│   ├── ReentrancyVulnerable.sol      — Reentrancy in withdraw (Flag 1: drain contract)
│   ├── FlashLoanVulnerable.sol       — Spot-price oracle + SimpleToken (Flag 1: manipulate oracle)
│   ├── AttackReentrancy.sol          — Exploit contract for reentrancy challenge
│   └── AttackOverflow.sol            — Exploit contract for overflow challenge
├── scripts/
│   └── deploy.js                     — Deploys all 5 contracts, funds Reentrancy with 100 ETH
├── hardhat.config.js                 — Hardhat config (Solidity 0.8.19, local network)
├── package.json                      — npm dependencies
├── run.sh                            — Master start script (compile + deploy)
├── start.sh                          — Quick restart
├── stop.sh                           — Stop Hardhat node
├── status.sh                         — Health check
├── solve.md                          — Full walkthrough (all 10 flags)
├── task.txt                          — Challenge list
├── report.md                         — Student submission template
└── README.md                         — This file
```

## The 10 Flags

### Phase 1 — Free Flags (No Exploit Needed)

| # | Contract | Flag | How |
|---|----------|------|-----|
| 1 | AccessControl Flag 0 | `FLAG{bypass_artist}` | Call `getFlag(0)` |
| 2 | Overflow Flag 0 | `FLAG{overflow_master}` | Call `getFlag(0)` |
| 3 | Reentrancy Flag 0 | `FLAG{reentrancy_king}` | Call `getFlag(0)` |
| 4 | FlashLoan Flag 0 | `FLAG{flash_borrower}` | Call `getFlag(0)` |
| 5 | SimpleToken Flag 0 | `FLAG{token_hacker}` | Call `getTokenFlag(0)` |

### Phase 2 — Exploitation (Must Trigger Vulnerability)

| # | Contract | Flag | Exploit |
|---|----------|------|---------|
| 6 | AccessControl Flag 1 | `FLAG{admin_abuse}` | Call `changeOwner()` — no access control |
| 7 | Overflow Flag 1 | `FLAG{integer_overflow}` | Mint 200 + 56 shares → uint8 wraps to 0 |
| 8 | Reentrancy Flag 1 | `FLAG{flash_drainer}` | Reentrancy attack — drain all ETH |
| 9 | FlashLoan Flag 1 | `FLAG{oracle_manipulator}` | Deposit tokens to change spot oracle price |
| 10 | SimpleToken Flag 1 | `FLAG{token_drainer}` | Transfer all VTKN tokens to another address |

## Getting Flags

```bash
# Load addresses (auto-generated on deploy)
source ~/.chainsec-addresses 2>/dev/null || true

# Or check deploy log for addresses
cat /tmp/chainsec-deploy.log

# Read a flag
cast call <CONTRACT_ADDRESS> "getFlag(uint256)(string)" 0 --rpc-url http://localhost:8545
```

## Pre-funded Accounts

| # | Address | Balance |
|---|---------|---------|
| 0 (deployer) | `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266` | ~99 ETH |
| 1 | `0x70997970C51812dc3A010C7d01b50e0d17dc79C8` | 10,000 ETH |
| 2 | `0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC` | 10,000 ETH |
| 3 | `0x90F79bf6EB2c4f870365E785982E1f101E93b906` | 10,000 ETH |
| 4 | `0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65` | 10,000 ETH |

**Mnemonic:** `test test test test test test test test test test test junk`
**Chain ID:** 31337

---

*For learning and CTF purposes only. Never use test keys on mainnet.*
