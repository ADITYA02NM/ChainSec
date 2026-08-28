# ChainSec — Full Setup Guide (Debian 13)

Step-by-step guide to get the blockchain CTF lab running on a fresh Debian 13 (Trixie) VM. Follow each section in order.

---

## Prerequisites

| Requirement | Minimum | Recommended |
|-------------|---------|-------------|
| OS | Debian 13 (Trixie) | Any recent Debian/Ubuntu |
| Disk | 30 GB | 40 GB+ (security tools are heavy) |
| RAM | 4 GB | 8 GB |
| Network | Internet (first run only) | — |

### Quick Check

```bash
lsb_release -a          # Should show Debian 13 (trixie)
df -h /                 # Needs 30GB+ free
free -h                 # Needs 4GB+ RAM
```

---

## Phase 1 — System Packages

```bash
sudo apt update && sudo apt install -y \
  build-essential curl wget git \
  python3 python3-pip python3-venv \
  nmap netcat-traditional socat jq \
  docker.io docker-compose-v2
```

**Debian 13 note:** Python is "externally managed" (PEP 668). Every `pip3 install` must include `--break-system-packages`. This is expected and safe on a dedicated lab VM.

```bash
# Verify
python3 --version      # Should be 3.11+
docker --version       # Should show Docker version
```

---

## Phase 2 — Foundry (Anvil, Forge, Cast)

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc        # IMPORTANT — adds foundry to PATH
foundryup               # Installs forge, cast, anvil, chisel
```

If `forge` is not found after `foundryup`:

```bash
# Manual PATH fix — add to ~/.bashrc
echo 'export PATH="$HOME/.config/.foundry/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

**Verify:**

```bash
forge --version    # Should show forge 1.x.x
cast --version     # Should show cast 1.x.x
anvil --version    # Should show anvil 1.x.x
```

---

## Phase 3 — Security Analysis Tools

### Slither (Static Analyzer)

```bash
pip3 install --break-system-packages slither-analyzer
```

**Verify:** `slither --version`

### Echidna (Fuzzer)

```bash
wget -q https://github.com/crytic/echidna/releases/latest/download/echidna -O /tmp/echidna
chmod +x /tmp/echidna
sudo mv /tmp/echidna /usr/local/bin/echidna
```

**Verify:** `echidna --version`

### Mythril (Optional — Heavy)

Mythril pulls 50+ Python dependencies and needs ~2GB disk. Install only if you have space:

```bash
pip3 install --break-system-packages mythril
```

**Verify:** `myth version`

> **Tip:** If disk is tight, skip Mythril. Slither + Echidna + Foundry covers 95% of CTF needs.

---

## Phase 4 — Clone & Build

```bash
git clone https://github.com/ADITYA02NM/ChainSec.git
cd ChainSec
chmod +x run.sh start.sh stop.sh status.sh
```

Build the contracts:

```bash
cd contracts
forge install foundry-rs/forge-std --no-commit
forge build --contracts src/ChainSetup.sol
cd ..
```

**Expected:** `Compiler run successful!` with no errors.

---

## Phase 5 — Start the Lab

```bash
./run.sh
```

This will:
1. Check prerequisites (forge, cast, anvil)
2. Install forge-std dependency
3. Compile Solidity contracts
4. Start Anvil blockchain (localhost:8545)
5. Deploy ChainSetup + FakeToken
6. Seed all 10 CTF challenge states
7. Print the contract address

**Verify it's running:**

```bash
./status.sh
# Or manually:
cast call $(cat /tmp/chainsec_address.txt) "getFlag(uint256)" 0 --rpc-url http://localhost:8545
# Should return: FLAG{wallet_whisperer}
```

---

## Quick Reference

| Command | Action |
|---------|--------|
| `./run.sh` | Full start (compile + deploy + seed) |
| `./start.sh` | Quick restart (no recompile) |
| `./stop.sh` | Stop blockchain |
| `./status.sh` | Health check |
| `cat task.txt` | View all 10 challenges |
| `cat solve.md` | Full walkthrough (no peeking!) |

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

### "sgdisk: command not found" when resizing disk

Debian 13 doesn't ship `sgdisk`. Use `parted` instead:

```bash
sudo parted -sf /dev/sda fix          # Fix GPT table (flags BEFORE device!)
sudo resize2fs /dev/sda2              # Grow filesystem
```

**Critical:** `-sf` must come BEFORE the device name. `parted /dev/sda fix -s` will NOT work.

### Disk full during tool installation

Mythril pulls 50+ dependencies. If you run out of space:

```bash
pip3 cache purge --break-system-packages   # Free cached downloads
```

Or skip Mythril entirely — Slither + Echidna is sufficient for CTF.

### Anvil won't start (port 8545 in use)

```bash
# Kill any existing Anvil
pkill -f anvil
sleep 2
# Then run again
./run.sh
```

### Contracts fail to compile

Ensure you're in the project root and forge-std is installed:

```bash
cd ChainSec/contracts
forge install foundry-rs/forge-std --no-commit
forge build --contracts src/ChainSetup.sol
```

### "nonce too low" errors during setup

This happens if you re-run setup on a dirty chain. Restart cleanly:

```bash
./stop.sh
sleep 2
./run.sh
```

---

## After Reboot

Anvil runs in-memory — all state is lost on reboot. To restart:

```bash
cd ~/ChainSec
./run.sh
```

To auto-start on boot (optional):

```bash
sudo tee /etc/systemd/system/chainsec-anvil.service << 'EOF'
[Unit]
Description=ChainSec Anvil Blockchain
After=network.target

[Service]
Type=simple
User=YOUR_USERNAME
ExecStart=/home/YOUR_USERNAME/.config/.foundry/bin/anvil --host 0.0.0.0 --port 8545 --accounts 20 --balance 10000 --chain-id 1337
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable chainsec-anvil
sudo systemctl start chainsec-anvil
```

---

## Disk Resize (If VM Runs Out of Space)

If your VM disk is too small, power it off and expand the virtual disk, then:

```bash
# 1. Fix GPT backup table
sudo parted -sf /dev/sda fix

# 2. Resize partition (interactive)
sudo fdisk /dev/sda
# Press: d → 2 → n → 2 → (accept default first sector) → (accept default last sector) → w

# 3. Grow filesystem
sudo resize2fs /dev/sda2

# 4. Verify
df -h /
```

**Note:** `parted resizepart` doesn't suppress the "partition in use" warning even with `-sf`. Use `fdisk` for in-use partitions.
