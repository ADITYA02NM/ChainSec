#!/bin/bash
# ChainSec — Check status

RPC="http://localhost:8545"

echo "════════════════════════════════════════════"
echo "  ChainSec Status"
echo "════════════════════════════════════════════"

# Check Anvil
if cast block-number --rpc-url "$RPC" >/dev/null 2>&1; then
  BLOCK=$(cast block-number --rpc-url "$RPC")
  echo "  Anvil:     ✅ RUNNING (block: $BLOCK)"
else
  echo "  Anvil:     ❌ STOPPED"
  echo "  Run ./run.sh to start"
  exit 0
fi

# Check contract
if [ -f /tmp/chainsec_address.txt ]; then
  ADDR=$(cat /tmp/chainsec_address.txt)
  echo "  Contract:  ✅ $ADDR"

  # Test flag retrieval
  FLAG0=$(cast call "$ADDR" "getFlag(uint256)" 0 --rpc-url "$RPC" 2>/dev/null || echo "error")
  echo "  Flag 0:    $FLAG0"
else
  echo "  Contract:  ❌ NOT DEPLOYED"
fi

echo ""
echo "  RPC: $RPC"
echo "  Chain ID: 1337"
echo ""
