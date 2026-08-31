#!/bin/bash
# ChainSec — Check status

RPC="http://localhost:8545"

echo "════════════════════════════════════════════"
echo "  ChainSec Status"
echo "════════════════════════════════════════════"

# Check Hardhat node
if curl -s "$RPC" -X POST \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
  2>/dev/null | grep -q "result"; then
  BLOCK=$(curl -s "$RPC" -X POST \
    -H "Content-Type: application/json" \
    -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
    2>/dev/null | grep -oP '"result":"0x\K[0-9a-fA-F]+')
  BLOCK_DEC=$((16#$BLOCK))
  echo "  Hardhat:   RUNNING (block: $BLOCK_DEC)"
else
  echo "  Hardhat:   STOPPED"
  echo "  Run ./run.sh to start"
  exit 0
fi

# Check deploy log for contract addresses
if [ -f /tmp/chainsec-deploy.log ]; then
  echo ""
  echo "  Contract Addresses:"
  grep -oP '(SimpleToken|FlashLoan|Reentrancy|Overflow|AccessControl):\s*0x[a-fA-F0-9]+' /tmp/chainsec-deploy.log | while IFS=: read -r name addr; do
    echo "    $name: $addr"
  done
else
  echo "  Contracts: NOT DEPLOYED (no deploy log found)"
fi

echo ""
echo "  RPC: $RPC"
echo "  Chain ID: 31337"
echo ""
