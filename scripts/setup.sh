#!/bin/bash
# ChainSec — Deploy contracts and seed on-chain state for all 10 CTFs
# Called by run.sh after Anvil is ready

set -e

RPC="http://localhost:8545"
DEPLOYER_KEY="0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
DEPLOYER="0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266"
ACCOUNT1="0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
ACCOUNT2="0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC"
ACCOUNT3="0x90F79bf6EB2c4f870365E785982E1f101E93b906"
ACCOUNT4="0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONTRACTS_DIR="$SCRIPT_DIR/../contracts"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   ChainSec — On-Chain Setup Script           ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ─── 1. Deploy ChainSetup ───
echo "[1/8] Deploying ChainSetup contract..."
DEPLOY_OUTPUT=$(cd "$CONTRACTS_DIR" && forge create src/ChainSetup.sol:ChainSetup \
  --rpc-url "$RPC" \
  --private-key "$DEPLOYER_KEY" \
  --broadcast 2>&1)
echo "$DEPLOY_OUTPUT"

CHAIN_SETUP_ADDRESS=$(echo "$DEPLOY_OUTPUT" | grep -oP 'Deployed to: \K0x[a-fA-F0-9]+' || true)
if [ -z "$CHAIN_SETUP_ADDRESS" ]; then
  CHAIN_SETUP_ADDRESS=$(echo "$DEPLOY_OUTPUT" | grep -oP '0x[a-fA-F0-9]{40}' | tail -1)
fi
echo "   [+] ChainSetup at: $CHAIN_SETUP_ADDRESS"
echo "$CHAIN_SETUP_ADDRESS" > /tmp/chainsec_address.txt

# ─── 2. Deploy FakeToken (Lab 2-2) ───
echo "[2/8] Deploying FakeToken contract..."
FAKE_OUTPUT=$(cd "$CONTRACTS_DIR" && forge create src/FakeToken.sol:FakeToken \
  --rpc-url "$RPC" \
  --private-key "$DEPLOYER_KEY" \
  --broadcast 2>&1)
echo "$FAKE_OUTPUT"

FAKE_TOKEN_ADDRESS=$(echo "$FAKE_OUTPUT" | grep -oP 'Deployed to: \K0x[a-fA-F0-9]+' || true)
if [ -z "$FAKE_TOKEN_ADDRESS" ]; then
  FAKE_TOKEN_ADDRESS=$(echo "$FAKE_OUTPUT" | grep -oP '0x[a-fA-F0-9]{40}' | tail -1)
fi
echo "   [+] FakeToken at: $FAKE_TOKEN_ADDRESS"

# Register FakeToken in ChainSetup
cast send "$CHAIN_SETUP_ADDRESS" "setFakeTokenAddress(address)" "$FAKE_TOKEN_ADDRESS" \
  --rpc-url "$RPC" --private-key "$DEPLOYER_KEY" && \
  echo "   [+] FakeToken registered in ChainSetup"

# ─── 3. Seed test transactions (Lab 1-2: Tx Forensics) ───
echo "[3/8] Planting suspicious transaction (Lab 1-2)..."
FLAG_MSG="FLAG{data_detective}"

FLAG_HEX=""
for (( i=0; i<${#FLAG_MSG}; i++ )); do
  FLAG_HEX+=$(printf '%02x' "'${FLAG_MSG:$i:1}")
done
FLAG_LEN=${#FLAG_MSG}

HIDDEN_DATA="0x8d80ff0a"
HIDDEN_DATA="${HIDDEN_DATA}0000000000000000000000000000000000000000000000000000000000000020"
HIDDEN_DATA="${HIDDEN_DATA}$(printf '%064x' $FLAG_LEN)"
HIDDEN_DATA="${HIDDEN_DATA}${FLAG_HEX}"

CURRENT_LEN=$((${#HIDDEN_DATA} - 2))
PAD_NEEDED=$(( (32 - (CURRENT_LEN % 32)) % 32 ))
if [ "$PAD_NEEDED" -gt 0 ]; then
  PAD=$(printf '%0*d' "$PAD_NEEDED" 0)
  HIDDEN_DATA="${HIDDEN_DATA}${PAD}"
fi

NONCE=$(cast nonce "$DEPLOYER" --rpc-url "$RPC")
cast rpc eth_sendTransaction "{
  \"from\": \"$DEPLOYER\",
  \"to\": \"$ACCOUNT1\",
  \"value\": \"0x0\",
  \"data\": \"$HIDDEN_DATA\",
  \"nonce\": \"0x$(printf '%x' $NONCE)\"
}" --rpc-url "$RPC" && echo "   [+] Suspicious tx planted" || echo "   [!] Suspicious tx failed"

# ─── 4. Hash preimage challenge (Lab 2-1: Key Recovery) ───
echo "[4/8] Planting hash challenge (Lab 2-1)..."
PREIMAGE="private-key-recovery-challenge"
PREIMAGE_HASH=$(cast keccak "$PREIMAGE")
echo "   Hash: $PREIMAGE_HASH"

NONCE2=$(cast nonce "$DEPLOYER" --rpc-url "$RPC")
cast rpc eth_sendTransaction "{
  \"from\": \"$DEPLOYER\",
  \"to\": \"$ACCOUNT4\",
  \"value\": \"0x$(printf '%016x' 1337000000000000)\",
  \"data\": \"$PREIMAGE_HASH\",
  \"nonce\": \"0x$(printf '%x' $NONCE2)\"
}" --rpc-url "$RPC" && echo "   [+] Hash challenge planted" || echo "   [!] Hash tx failed"

# ─── 5. Fund tracing chain (Lab 2-3) ───
echo "[5/8] Creating fund tracing chain (Lab 2-3)..."
# Account0 -> Account1 (10 ETH) -> Account2 (9.5 ETH) -> Account3 (9 ETH) -> Account4 (8.5 ETH) -> random (8 ETH)
cast send "$ACCOUNT1" --value 10ether --rpc-url "$RPC" --private-key "$DEPLOYER_KEY" && \
  echo "   [+] Hop 1: Account0 -> Account1 (10 ETH)"

# Get Account1's key
ACCT1_KEY="0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d"
cast send "$ACCOUNT2" --value 9.5ether --rpc-url "$RPC" --private-key "$ACCT1_KEY" && \
  echo "   [+] Hop 2: Account1 -> Account2 (9.5 ETH)"

ACCT2_KEY="0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a"
cast send "$ACCOUNT3" --value 9ether --rpc-url "$RPC" --private-key "$ACCT2_KEY" && \
  echo "   [+] Hop 3: Account2 -> Account3 (9 ETH)"

ACCT3_KEY="0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6"
cast send "$ACCOUNT4" --value 8.5ether --rpc-url "$RPC" --private-key "$ACCT3_KEY" && \
  echo "   [+] Hop 4: Account3 -> Account4 (8.5 ETH)"

ACCT4_KEY="0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a"
cast send "$ACCOUNT1" --value 8ether --rpc-url "$RPC" --private-key "$ACCT4_KEY" && \
  echo "   [+] Hop 5: Account4 -> Account1 (8 ETH) — end of chain"

# ─── 6. Fund the VulnerableBank (Lab 3-1) ───
echo "[6/8] Funding VulnerableBank with 200 ETH..."
cast send "$CHAIN_SETUP_ADDRESS" --value 200ether \
  --rpc-url "$RPC" --private-key "$DEPLOYER_KEY" && \
  echo "   [+] Bank funded with 200 ETH" || \
  echo "   [!] Could not fund bank"

# ─── 7. Fund the Vault (Lab 3-2) ───
echo "[7/8] Funding Vault with 100 ETH..."
cast send "$CHAIN_SETUP_ADDRESS" --value 100ether \
  --rpc-url "$RPC" --private-key "$DEPLOYER_KEY" && \
  echo "   [+] Vault funded with 100 ETH" || \
  echo "   [!] Could not fund vault"

# ─── 8. Fund the FlashLoanPool (Lab 3-3) ───
echo "[8/8] Funding FlashLoanPool with 50 ETH..."
cast send "$CHAIN_SETUP_ADDRESS" --value 50ether \
  --rpc-url "$RPC" --private-key "$DEPLOYER_KEY" && \
  echo "   [+] Pool funded with 50 ETH" || \
  echo "   [!] Could not fund pool"

# ─── Summary ───
echo ""
echo "══════════════════════════════════════════════"
echo " Setup Complete!"
echo "══════════════════════════════════════════════"
BLOCK_NUM=$(cast block-number --rpc-url "$RPC" 2>/dev/null || echo "?")
echo "   Block number:  $BLOCK_NUM"
echo "   Chain ID:      1337"
echo "   ChainSetup:    $CHAIN_SETUP_ADDRESS"
echo "   FakeToken:     $FAKE_TOKEN_ADDRESS"
echo "   Flags stored:  getFlag(0) through getFlag(9)"
echo ""
echo "   Run 'cat /tmp/chainsec_address.txt' to get contract address"
echo ""
