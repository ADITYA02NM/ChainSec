# ChainSec

**Blockchain Security CTF Lab — 10 Challenges · 3 Phases · 10 Flags**

A hands-on blockchain security training lab running on Debian 13. Boot the chain, attack the contracts, capture the flags.

---

## Quick Start

```bash
# Clone the repo
git clone https://github.com/ADITYA02NM/ChainSec.git
cd ChainSec

# Make scripts executable
chmod +x run.sh start.sh stop.sh status.sh

# Start the lab (handles compile + deploy + seed)
./run.sh
```

## Prerequisites

### System (Debian 13)

```bash
sudo apt update && sudo apt install -y \
  build-essential curl wget git \
  python3 python3-pip python3-venv \
  nmap netcat-traditional socat jq
```

### Foundry (Anvil, Forge, Cast)

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc        # Required — adds foundry to PATH
foundryup
```

**If `forge` is not found after install:**
```bash
echo 'export PATH="$HOME/.config/.foundry/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Security Tools (Optional but Recommended)

```bash
# Slither — static analyzer
pip3 install --break-system-packages slither-analyzer

# Echidna — fuzzer
wget -q https://github.com/crytic/echidna/releases/latest/download/echidna -O /tmp/echidna
chmod +x /tmp/echidna && sudo mv /tmp/echidna /usr/local/bin/echidna

# Mythril — optional, heavy (~2GB disk)
pip3 install --break-system-packages mythril
```

> **Debian 13 note:** Every `pip3 install` needs `--break-system-packages` (PEP 668). This is normal on Debian 13.

## Architecture

```
Debian 13 Machine
├── Anvil (Foundry)     — Local Ethereum node, port 8545
├── ChainSetup.sol      — Master contract with 10 flags
├── FakeToken.sol       — Malicious token for Lab 2-2
├── cast / forge        — CLI tools for chain interaction
└── python3             — Scripting and analysis
```

## The 10 CTFs

### Phase 1 — Fundamentals
| # | Challenge | Difficulty | Flag |
|---|-----------|------------|------|
| 1-1 | Key Derivation | ★☆☆☆☆ | `FLAG{wallet_whisperer}` |
| 1-2 | Transaction Forensics | ★★☆☆☆ | `FLAG{data_detective}` |
| 1-3 | Gas Optimizer | ★★☆☆☆ | `FLAG{gas_master}` |
| 1-4 | Contract Reader | ★★★☆☆ | `FLAG{contract_reader}` |

### Phase 2 — Security Audit
| # | Challenge | Difficulty | Flag |
|---|-----------|------------|------|
| 2-1 | Private Key Recovery | ★★★☆☆ | `FLAG{key_resurrection}` |
| 2-2 | Phishing Detection | ★★★☆☆ | `FLAG{scam_spotter}` |
| 2-3 | Fund Tracing | ★★★★☆ | `FLAG{follow_the_money}` |

### Phase 3 — Exploitation
| # | Challenge | Difficulty | Flag |
|---|-----------|------------|------|
| 3-1 | Reentrancy Attack | ★★★★☆ | `FLAG{reentrancy_king}` |
| 3-2 | Access Control Bypass | ★★★★☆ | `FLAG{bypass_artist}` |
| 3-3 | Flash Loan Exploit | ★★★★★ | `FLAG{flash_borrower}` |

## Getting Flags

```bash
CONTRACT=$(cat /tmp/chainsec_address.txt)
cast call $CONTRACT "getFlag(uint256)" <INDEX> --rpc-url http://localhost:8545
```

## Scripts

| Script | Description |
|--------|-------------|
| `./run.sh` | Start everything: Anvil + deploy contracts + show info |
| `./start.sh` | Restart without reinstall |
| `./stop.sh` | Stop the blockchain |
| `./status.sh` | Health check |

## Files

```
ChainSec/
├── run.sh                          # Master start script
├── start.sh                        # Quick restart
├── stop.sh                         # Stop blockchain
├── status.sh                       # Health check
├── task.txt                        # Challenge list (put on Desktop)
├── contracts/
│   ├── foundry.toml                # Forge config
│   ├── remappings.txt              # Import mappings
│   └── src/
│       ├── ChainSetup.sol          # Master CTF contract
│       └── FakeToken.sol           # Malicious token
├── scripts/
│   ├── start-anvil.sh              # Launch Anvil
│   └── setup.sh                    # Deploy + seed state
├── challenges/
│   ├── phase1/                     # 4 hint files
│   ├── phase2/                     # 3 hint files
│   └── phase3/                     # 3 hint files
├── solve.md                        # Walkthrough guide
├── report.md                       # Submission template
├── SETUP.md                        # Detailed setup guide
├── blockchain-labs-challenges.md   # Full curriculum (385 lines)
└── README.md                       # This file
```

## Pre-funded Accounts

| # | Address | Private Key |
|---|---------|-------------|
| 0 | `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266` | `0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80` |
| 1 | `0x70997970C51812dc3A010C7d01b50e0d17dc79C8` | `0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d` |
| 2 | `0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC` | `0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a` |
| 3 | `0x90F79bf6EB2c4f870365E785982E1f101E93b906` | `0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6` |
| 4 | `0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65` | `0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a` |

**Mnemonic:** `test test test test test test test test test test test junk`
**Chain ID:** 1337

---

*For learning and CTF purposes only. Never use test keys on mainnet.*
