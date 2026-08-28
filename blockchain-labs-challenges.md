# Blockchain Labs — Challenge Specifications

Difficulty ramp: Labs 1–3 warm-up (no flags), 4–7 applied (partial flags), 8–10 CTF (full flags).
All chain interaction assumes a local dev chain (Anvil/Hardhat) or a testnet — **never mainnet keys**.

---

## Lab 1 — What is Blockchain? *(Theory · 3 quiz questions · 0 flags)*

**Format:** multiple choice, auto-graded, 2 of 3 correct to pass.

**Q1 — Immutability mechanism**
> A tamperer edits the amount in a transaction inside block #47 of a 100-block chain. What makes this detectable?
>
> A. Every node stores a signed copy of every transaction amount
> B. Block #47's hash changes, so block #48's `prevHash` no longer matches — and every block after it breaks
> C. The transaction's digital signature expires after a fixed number of blocks
> D. Miners re-download the chain hourly and compare file sizes
>
> **Answer: B.** Immutability isn't "can't be changed" — it's "can't be changed *cheaply and silently*." The tamperer would have to redo the proof-of-work for block 47 and every block after it, faster than the honest network builds new ones.

**Q2 — Decentralization vs. distribution**
> A bank runs its ledger across 200 servers in 12 countries. Every server holds a full copy. Is this a blockchain?
>
> A. Yes — the ledger is replicated across many machines
> B. Yes, if the servers use SHA-256 hashing
> C. No — it's distributed but not decentralized; one entity still controls write access and can rewrite history
> D. No — blockchains require more than 200 nodes
>
> **Answer: C.** Tests the distinction students most often get wrong. Distribution is about *where the data lives*; decentralization is about *who decides what's valid*.

**Q3 — "Trustless"**
> "Trustless" in a blockchain context means:
>
> A. No trust is required anywhere in the system
> B. You don't need to trust any specific participant, because you can independently verify the rules were followed
> C. Participants are anonymous, so they can't be trusted
> D. The system has no administrators
>
> **Answer: B.** Point out in the debrief that you still trust the *code*, the *cryptography*, and your own client software — the shift is from trusting a party to trusting a verifiable process.

---

## Lab 2 — Blocks & Chains *(Sandbox · Build & validate a block · 0 flags)*

### Challenge 2A — Build a block
Give students this struct and a `sha256` helper:

```js
block = {
  index: 4,
  timestamp: 1735689600,
  data: "alice->bob:25",
  prevHash: "0000a3f2...",   // supplied
  nonce: 0
}
hash = sha256(index + timestamp + data + prevHash + nonce)
```

**Task:** find a `nonce` such that the hash starts with `0000`.
Expected: ~65k iterations, sub-second in JS. Auto-check: recompute their hash server-side and verify the prefix.

### Challenge 2B — Find the tampered block
Ship a JSON file of 6 blocks. One of them has had its `data` field edited *after* the fact, so its stored `hash` no longer matches its contents.

**Task:** return the index of the corrupted block **and** state whether every block after it is also invalid (it is — the `prevHash` links break).

**Design note:** make the tampered block #3 of 6, so students see the cascade. Bonus prompt: *"What would an attacker need to do to make this chain look valid again?"* → re-mine blocks 3, 4, 5, 6.

### Challenge 2C — Difficulty intuition
Ask them to time mining at difficulty `000` vs `0000` vs `00000` and plot it. Expected observation: each extra zero is ~16× more work (hex), not 10×. Good hook into Lab 5.

---

## Lab 3 — Transactions *(Sandbox · Send ETH, decode raw tx · 0 flags)*

### Challenge 3A — Send and confirm
On the local chain: send `0.5 ETH` from the funded account to a target address, then report the tx hash, the gas used, and the recipient's balance before/after. Auto-check: query the chain for a tx matching `(from, to, value)`.

### Challenge 3B — Decode a raw transaction
Hand them a raw signed tx hex blob (generate it yourself from the dev chain so you control the answer). They must extract and submit:

| Field | |
|---|---|
| nonce | |
| gasLimit | |
| to | |
| value (in ETH) | |
| chainId | |
| **sender address** | ← recovered from `v, r, s`, not stored in the tx |

The sender field is the teaching moment: **the "from" address is nowhere in the transaction.** It's recovered from the signature. Let them try to find it in the bytes first, then reveal.

### Challenge 3C — UTXO vs account model
> Alice has three UTXOs: 3 ETH, 1 ETH, 0.4 ETH. She wants to pay Bob 3.2 ETH with a 0.1 fee.
> 1. Which inputs must she select, and what outputs does the transaction create?
> 2. Same payment on an account-model chain — what changes in the state trie?
>
> **Answer:** inputs 3 + 0.4 = 3.4 → outputs: 3.2 to Bob, 0.1 change back to Alice, 0.1 to fee. Account model: two balance integers are updated, Alice's nonce increments, no change output exists. Follow-up: *why does the UTXO model give better parallel validation, and the account model better contract ergonomics?*

---

## Lab 4 — Wallets & Keys *(Mixed · `FLAG{key_derivation_master}`)*

### Theory checkpoint (gate)
Two questions before the sandbox unlocks:
1. Order the derivation chain correctly: `entropy → mnemonic → seed → master key → child key → public key → address`.
2. If someone has your **xpub** at `m/44'/60'/0'`, what can they do? (Answer: derive every public address under that branch and watch all your funds — but not spend. If they *also* get one hardened-parent child *private* key, the whole branch's private keys fall out. This is the xpub-leak lesson.)

### Challenge 4A — Generate and verify
Generate a keypair. Submit the public key and address. Auto-check: derive the address from their submitted pubkey (keccak256, last 20 bytes) and confirm it matches. Catches students who paste a random address.

### Challenge 4B — The path hunt *(flag challenge)*
Give students:
- a fixed BIP-39 mnemonic (a well-known test phrase — never a real one)
- a **target address**

The target address sits at a non-obvious path, e.g. `m/44'/60'/0'/0/37`. Students must scan the derivation tree and report the exact path.

**Award `FLAG{key_derivation_master}` on the correct path string.**

Tuning: index 37 is findable with a 100-index loop — enough that they must *write* the loop, not guess. For a harder tier, put it at `m/44'/60'/2'/1/14` so they have to vary account and change levels too.

Hint ladder: (1) "The path has five levels." (2) "Account and change aren't both zero." (3) reveal the account index.

---

## Lab 5 — Consensus *(Theory · 4 quiz questions · 0 flags)*

**Q1 — What PoW actually buys**
> Proof-of-Work secures a chain primarily because:
>
> A. Hashing is impossible to reverse
> B. Rewriting history requires redoing all subsequent work, which costs real-world energy an attacker must outspend the honest network to afford
> C. Miners are verified and licensed
> D. Blocks are encrypted with the miner's private key
>
> **Answer: B.**

**Q2 — PoS penalty model**
> The core security difference between PoW and PoS is that PoS shifts the cost of attacking from ______ to ______.
>
> A. hardware and electricity → capital that can be slashed
> B. bandwidth → storage
> C. miners → users
> D. hashing → encryption
>
> **Answer: A.** Debrief: "nothing at stake" and how slashing answers it.

**Q3 — BFT threshold**
> A classical BFT consensus protocol needs `n ≥ 3f + 1` nodes to tolerate `f` faulty ones. You need to survive 4 malicious validators. Minimum validator count?
>
> A. 9 B. 12 C. 13 D. 16
>
> **Answer: C — 13.** Make them show the arithmetic.

**Q4 — 51% scope**
> An attacker controls 51% of hashpower. Which is **not** possible for them?
>
> A. Reversing their own recent transactions (double-spend)
> B. Censoring transactions from being included
> C. Spending coins from an address whose private key they don't have
> D. Mining most of the new blocks
>
> **Answer: C.** The most valuable misconception to kill: majority hashpower does not break signatures.

---

## Lab 6 — Smart Contracts Intro *(Sandbox · Deploy SimpleStorage · 0 flags)*

### Challenge 6A — Deploy
Compile and deploy:

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleStorage {
    uint256 private value;
    event ValueChanged(address indexed by, uint256 newValue);

    function set(uint256 _v) public { value = _v; emit ValueChanged(msg.sender, _v); }
    function get() public view returns (uint256) { return value; }
}
```
Submit the deployed address. Auto-check: fetch `eth_getCode` at that address and confirm non-empty.

### Challenge 6B — Write and read
Call `set(424242)`, then `get()`. Submit the tx hash of the write. Auto-check: read `get()` from their contract and expect `424242`.

### Challenge 6C — Read the event log
From the receipt of their `set()` call, extract the `ValueChanged` event and submit the indexed `by` address. Teaches that indexed params live in `topics[]`, not `data`.

### Challenge 6D — Free vs. paid
> Why does `get()` cost 0 gas from your script but `set()` costs ~26,000?
>
> **Answer:** `get()` is a local `eth_call` against one node's state — no consensus, no state change. `set()` writes to storage, so every node must execute and store it. Note that calling `get()` *from inside another contract* is not free.

---

## Lab 7 — Gas & Fees *(Mixed · `FLAG{gas_optimizer}`)*

### Challenge 7A — Fee arithmetic
> A tx uses 21,000 gas. Base fee is 18 gwei, priority fee 2 gwei, max fee 40 gwei.
> 1. What does the sender actually pay?
> 2. How much goes to the validator, and how much is burned?
> 3. If base fee spikes to 45 gwei before inclusion, what happens?
>
> **Answers:** (1) effective price = 18 + 2 = 20 gwei → 420,000 gwei = 0.00042 ETH. (2) validator gets 2 gwei × 21,000 = 0.000042 ETH; 18 gwei × 21,000 = 0.000378 ETH is burned. (3) max fee < base fee, so the tx is simply not includable until base fee falls back — it doesn't fail, it waits.

### Challenge 7B — Measure the cost of storage
Have them measure gas for: writing a zero slot to non-zero (~20,000), non-zero to non-zero (~2,900), non-zero to zero (refund), and a memory-only operation (~3). Submit the four numbers. Point: **storage is ~7,000× more expensive than memory.**

### Challenge 7C — Beat the budget *(flag challenge)*
Give them this contract and a **gas budget of 55,000 for `update()`** (current cost ~120,000):

```solidity
contract Wasteful {
    uint256 public a;      // three separate slots
    uint256 public b;
    uint256 public c;
    string public label;

    function update(uint256 _a, uint256 _b, uint256 _c, string memory _l) public {
        a = _a;
        b = _b;
        c = _c;
        label = _l;
        for (uint256 i = 0; i < 3; i++) { a = a + 1; }   // repeated SSTORE in loop
    }
}
```

Optimizations they should find:
- Pack `a`, `b`, `c` into `uint64`s so all three share one 32-byte slot
- Accumulate in a memory variable, write to storage **once** after the loop
- `calldata` instead of `memory` for the string param
- `unchecked { ++i; }` in the loop
- Mark it `external` rather than `public`

Auto-check: deploy their submission, run `update()` with fixed args, assert `gasUsed < 55_000` **and** assert the final stored values match the reference implementation (so they can't optimize by deleting functionality).

**Award `FLAG{gas_optimizer}` when both assertions pass.**

---

## Lab 8 — Contract Security Intro *(CTF · `FLAG{security_auditor}`)*

Students are auditors, not attackers — they submit **findings**, and the flag is awarded for a correct audit report. No exploit code is required or accepted.

### The target contract

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Vault {
    mapping(address => uint256) public balances;
    address public owner;

    constructor() { owner = msg.sender; }

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw(uint256 amount) public {
        require(balances[msg.sender] >= amount, "insufficient");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
        balances[msg.sender] -= amount;
    }

    function setOwner(address newOwner) public {
        require(tx.origin == owner, "not owner");
        owner = newOwner;
    }

    function emergencyDrain() public {
        payable(owner).transfer(address(this).balance);
    }
}
```

### Submission format
For each finding: **vulnerability name · function · severity · one-line fix.**

### Answer key

| # | Function | Vulnerability | Severity | Fix |
|---|---|---|---|---|
| 1 | `withdraw` | **Reentrancy** — external call happens before the balance is decremented, so a re-entering call still sees the old balance | Critical | Apply checks-effects-interactions: decrement `balances[msg.sender]` *before* the call. Add `nonReentrant`. |
| 2 | `setOwner` | **`tx.origin` authentication** — any contract the owner is tricked into calling can pass this check, since `tx.origin` is the EOA at the start of the chain, not the immediate caller | High | Use `require(msg.sender == owner)`. |
| 3 | `emergencyDrain` | **Missing access control** — anyone can call it. It sends funds to `owner`, so combined with finding #2 it's a full drain path | Critical | Add an `onlyOwner` modifier. |

**Award `FLAG{security_auditor}` when all three are correctly identified and located.** Accept reasonable naming variants (e.g. "CEI violation" for #1).

### Bonus finding (extra credit)
`emergencyDrain` uses `.transfer()`, which forwards a fixed 2300 gas — if `owner` is ever set to a contract with a non-trivial `receive()`, the drain reverts permanently. Modern practice is `.call{value: x}("")` **with** reentrancy protection.

### Debrief prompt
Ask: *"Finding #3 alone lets anyone call the function, but the money still goes to the legitimate owner. Why is it still Critical?"* → Because vulnerabilities chain. #2 lets an attacker become the owner; #3 then pays them out. Single-finding severity is misleading.

---

## Lab 9 — Private Key Forensics *(CTF · `FLAG{forensic_specialist}`)*

> **Setup requirement:** every key in this lab is generated by you, on a local dev chain, specifically to be broken. Print this on the lab page: *these techniques work only against deliberately weakened key generation — this is why real wallets use OS-level CSPRNGs.*

### Challenge 9A — The brainwallet
Give students an address whose private key is `keccak256("<a single common English word>")`. Supply a 10,000-word wordlist.

**Task:** find the word, submit the address you derived to prove it matches.
Teaching point: humans are terrible entropy sources. Mention that real brainwallets were drained within seconds of funding, historically.

### Challenge 9B — 32 bits of entropy
Give an address whose key was generated by a broken PRNG seeded with a Unix timestamp inside a known 24-hour window.

**Task:** given the window, find the exact seed.
Sizing: 86,400 candidates — a few seconds of work, but they must write the derive-and-compare loop. This is a controlled miniature of the real 2018 wallet-generator bugs.

### Challenge 9C — Vanity address forensics
Give a transaction from an address starting `0xdead...`.

**Task:** estimate how many keypairs were tried on average to get that 4-byte prefix (≈ 16^8 ≈ 4.3 billion for 8 hex chars; scale to whatever prefix you use), then argue whether the vanity address was generated by a **local grinder** or a **third-party vanity service**.

Evidence to look for: a third-party service means someone else saw the key. Students should flag any funds sitting in a service-generated vanity address as at-risk. This is the actual forensic skill — reasoning about *who else could have the key*.

**Award `FLAG{forensic_specialist}` after all three are solved.** Require them to submit, alongside the flag answer, a two-sentence note on what key generation practice would have prevented each case.

---

## Lab 10 — Transaction Analysis *(CTF · `FLAG{trace_the_funds}`)*

Frame it as an incident: a lab "protocol" was drained, and students are the analysts.

### Challenge 10A — Decode the calldata
Give a raw calldata blob from a synthetic tx:

```
0xa9059cbb
000000000000000000000000<recipient address, 32-byte padded>
0000000000000000000000000000000000000000000000008ac7230489e80000
```

**Tasks:**
1. Identify the function from the 4-byte selector (`0xa9059cbb` = `transfer(address,uint256)`)
2. Decode both arguments
3. Convert the amount to human units (`0x8ac7230489e80000` = 10 × 10¹⁸ = 10 tokens)

Teaching point: the selector is `keccak256("transfer(address,uint256)")[0:4]` — have them compute it themselves rather than looking it up in a selector database.

### Challenge 10B — Trace the funds
Ship a JSON file of ~40 transactions across ~12 addresses. Buried in it: the drained funds move from the victim contract through 5 hops — including one **split** (amount divided across two addresses) and one **merge** (two paths recombining) — before landing at a final address.

**Task:** submit the final destination address and the full hop path.

Design notes:
- Add 3–4 decoy paths that dead-end at addresses with unrelated activity
- Include one hop where the amount changes slightly (a "fee") so students can't just grep for an exact value — they have to follow *timing and structure*, which is what real tracing looks like
- Keep every address synthetic; don't reuse real addresses from real incidents

### Challenge 10C — The hidden message
One transaction in the dataset carries a payload in its `data` field that isn't a valid function call — it's ASCII hex.

**Task:** decode it. It reads something like `Nice work. Now check the last hop's nonce.` Pointing them to a final detail that confirms the destination.

**Award `FLAG{trace_the_funds}` on the correct final address + hop path.**

### Debrief
Ask what this technique *can't* tell you: an address is not an identity. Tracing ends where off-chain information begins — exchange KYC, IP logs, subpoenas. Good place to close the course with the limits of on-chain analysis.

---

## Implementation notes

**Flag handling.** Store hashes, not plaintext — `sha256(flag + per_student_salt)` if you want to prevent flag sharing between students. If flags are static (as in the table), at minimum rate-limit submissions to ~5/minute to block brute force.

**Auto-grading.** Labs 2, 4, 6, 7, 9 can be fully machine-checked by re-deriving the answer from the student's submission. Lab 8 needs keyword matching on findings plus optional manual review. Lab 10 is exact-match on the address and path.

**Hint economy.** Three hints per CTF lab, each costing 10% of the lab's points. Lets stuck students progress without making the flag free.

**Reset safety.** Give each student an isolated chain instance (or at least a fresh, separately funded account). Lab 7 and Lab 8 in particular go wrong if students share state.

**Prerequisite chain.** Lab 4 assumes Lab 3's signature-recovery concept. Lab 9 assumes Lab 4's derivation. Lab 10 assumes Lab 6's ABI encoding. Gate them in order.

---

## Troubleshooting & Known Issues (Debian 13)

These are real problems encountered during lab development on Debian 13 (Trixie). Documented here so instructors and students don't hit the same walls.

### 1. `pip3 install` fails: "externally-managed-environment"

**Symptom:**
```
error: externally-managed-environment
× This environment is externally managed
```

**Cause:** Debian 13 enforces PEP 668 — Python packages installed system-wide via pip can conflict with apt-managed packages.

**Fix:** Always use the `--break-system-packages` flag:
```bash
pip3 install --break-system-packages slither-analyzer
pip3 install --break-system-packages mythril
```

This is safe on a dedicated lab VM. Do NOT use this flag on shared production systems.

### 2. `forge: command not found` after Foundry install

**Symptom:** `foundryup` completes but `forge`, `cast`, `anvil` are not found.

**Cause:** Foundry installs to `~/.config/.foundry/bin` which is not in PATH by default on Debian 13.

**Fix:**
```bash
echo 'export PATH="$HOME/.config/.foundry/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Or run `foundryup` again after sourcing bashrc.

### 3. `sgdisk: command not found` when resizing VM disk

**Symptom:** Trying to resize disk with `sgdisk` returns "command not found".

**Cause:** Debian 13 minimal installs don't include `sgdisk` (part of `gdisk` package).

**Fix:** Use `parted` instead:
```bash
sudo parted -sf /dev/sda fix
```

**Critical:** The `-sf` flags must come BEFORE the device name. The correct syntax is:
```bash
sudo parted -sf /dev/sda fix      # ✅ CORRECT
sudo parted /dev/sda fix -s       # ❌ WRONG — won't suppress prompts
```

For partition resize, use `fdisk` instead of `parted resizepart` (the latter doesn't suppress "partition in use" warnings):
```bash
sudo fdisk /dev/sda
# d → 2 → n → 2 → accept defaults → w
sudo resize2fs /dev/sda2
```

### 4. Disk full during security tool installation

**Symptom:** `pip3 install mythril` fails with "No space left on device" after downloading 50+ dependencies.

**Cause:** Mythril has a massive dependency tree (~2GB). Combined with a small VM disk, this fills up quickly.

**Fix:**
```bash
# Free pip cache first
pip3 cache purge --break-system-packages

# Check available space
df -h /

# If still tight, skip Mythril — it's optional
# Slither + Echidna + Foundry covers 95% of CTF needs
```

**Recommendation:** VM should have at least 40GB disk for the full lab with all tools.

### 5. Contracts fail to compile with `forge build`

**Symptom:** `forge build` throws import errors or "file not found" for `forge-std`.

**Cause:** `forge-std` dependency not installed.

**Fix:**
```bash
cd contracts
forge install foundry-rs/forge-std --no-commit
forge build --contracts src/ChainSetup.sol
```

### 6. "nonce too low" errors during setup

**Symptom:** `setup.sh` fails with nonce errors when seeding transactions.

**Cause:** Re-running setup on a chain that already has transactions from a previous run.

**Fix:**
```bash
./stop.sh
sleep 2
./run.sh    # Fresh chain, fresh nonces
```

### 7. Anvil won't start (port 8545 already in use)

**Symptom:** Anvil exits immediately or hangs.

**Fix:**
```bash
pkill -f anvil
sleep 2
./run.sh
```

### 8. Lost state after reboot

**Symptom:** After rebooting the VM, `./status.sh` shows no contracts or the chain is empty.

**Cause:** Anvil is an in-memory blockchain. All state is lost when the process stops (including reboots).

**Fix:** Just re-run the lab:
```bash
cd ~/ChainSec
./run.sh    # Recompiles, redeploys, reseeds everything
```

### 9. `parted -sf` doesn't resize in-use partitions

**Symptom:** `sudo parted -sf /dev/sda resizepart 2 ...` prompts "Warning: Partition /dev/sda2 is being used" even with `-sf`.

**Cause:** `parted` always warns about in-use partitions regardless of flags.

**Fix:** Use `fdisk` for in-use partitions (see Issue #3 above). Power off the VM first if using `parted`.

### 10. Security tools: which ones to install

| Tool | Purpose | Disk Space | Recommended? |
|------|---------|------------|--------------|
| **Foundry** (forge, cast, anvil) | Compile, deploy, interact | ~200MB | ✅ Required |
| **Slither** | Static analysis | ~50MB | ✅ Yes |
| **Echidna** | Fuzz testing | ~30MB | ✅ Yes |
| **Mythril** | Symbolic execution | ~2GB | ⚠️ Optional |

Minimum viable lab: **Foundry + Slither + Echidna** (~280MB)
Full lab: add **Mythril** (~2.3GB total)

---

*Last updated: August 2026. Tested on Debian 13 (Trixie) amd64.*
