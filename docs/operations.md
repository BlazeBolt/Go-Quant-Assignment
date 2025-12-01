### `operations.md`

````md
# Operational Runbook

This runbook describes how to run the system locally, perform a typical upgrade, and handle emergencies.

---

## 1. Local Development Setup

### 1.1 Start Solana Local Validator (optional, for on-chain tests)

```bash
solana-test-validator
````

### 1.2 Build and Test Anchor Program

```bash
cd upgrade_manager_program
anchor build
# anchor test   # when tests are added
```

### 1.3 Start PostgreSQL

```bash
sudo service postgresql start
```

### 1.4 Run Backend Service

```bash
cd backend
cargo run
```

The backend listens on:

```text
http://localhost:8080
```

---

## 2. Typical Upgrade Procedure (Dev/Test)

This is the normal flow for upgrading the DEX program.

### Step 1 – Deploy New Program Buffer

On Solana (localnet/testnet):

* Build new version of the program.
* Deploy it as an **upgradeable buffer account**.
* Note the `new_program_buffer` Pubkey.

*(This step is usually done via `anchor deploy` or `solana program deploy --program-id ...`.)*

---

### Step 2 – Initialize Governance (one-time)

Only needed once:

* `initialize_multisig` → set members + threshold (e.g. 3-of-5).
* `initialize_upgrade_state` → set authority + minimum timelock.

---

### Step 3 – Propose Upgrade (off-chain + on-chain)

Call backend:

```bash
curl -X POST http://localhost:8080/upgrade/propose \
  -H "Content-Type: application/json" \
  -d '{
    "new_program_buffer": "PubkeyOfNewBuffer",
    "description": "Upgrade to v2.0.0 with risk engine fixes"
  }'
```

* Backend creates a row in `upgrade_proposals`.
* Anchor program holds the on-chain proposal state.

---

### Step 4 – Collect Approvals

**On-chain**

* Multisig members call `approve_upgrade` with the proposal account.

**Off-chain (demo)**
Call:

```bash
curl -X POST http://localhost:8080/upgrade/<PROPOSAL_ID>/approve \
  -H "Content-Type: application/json" \
  -d '{"approver_pubkey":"Member1"}'

curl -X POST http://localhost:8080/upgrade/<PROPOSAL_ID>/approve \
  -H "Content-Type: application/json" \
  -d '{"approver_pubkey":"Member2"}'

curl -X POST http://localhost:8080/upgrade/<PROPOSAL_ID>/approve \
  -H "Content-Type: application/json" \
  -d '{"approver_pubkey":"Member3"}'
```

Once the threshold is reached (3 approvals), the proposal status becomes `TimelockActive`.

---

### Step 5 – Wait for Timelock

Check status:

```bash
curl http://localhost:8080/upgrade/<PROPOSAL_ID>/status
```

* Verify `status = "TimelockActive"`.
* Compare current time with `timelock_until`.

No execution is allowed before `timelock_until`.

---

### Step 6 – Execute Upgrade

**On-chain**

* Authority calls `execute_upgrade` on the Anchor program.
* Program validates:

  * authority
  * status
  * timelock

**Off-chain**

```bash
curl -X POST http://localhost:8080/upgrade/<PROPOSAL_ID>/execute
```

Backend updates status to `Executed` if timelock has expired.

---

### Step 7 – Start Account Migration

Call backend:

```bash
curl -X POST http://localhost:8080/migration/start \
  -H "Content-Type: application/json" \
  -d '{
    "proposal_id":"<PROPOSAL_ID>",
    "accounts":["Acc1","Acc2","Acc3"],
    "from_version":1,
    "to_version":2
  }'
```

Backend inserts migration rows for each account.

---

### Step 8 – Track Migration Progress

```bash
curl "http://localhost:8080/migration/progress?proposal_id=<PROPOSAL_ID>"
```

You get:

* `total_accounts`
* `migrated_accounts`
* `progress` (0.0 → 1.0)

In a full setup, a background worker would:

* submit on-chain `migrate_account` calls
* mark `migrated = true` as they succeed.

---

### Step 9 – Monitor via WebSocket

Connect a WebSocket client to:

```text
ws://localhost:8080/events
```

Example with `wscat`:

```bash
wscat -c ws://localhost:8080/events
```

* On connect: server sends `"connected to upgrade-events stream (stub)"`.
* Send `"ping"` → server replies `"pong"`.

In a production setup, this channel would push proposal/approval/migration/rollback events.

---

## 3. Emergency Procedures

### 3.1 Emergency Cancel (Before Execution)

If an issue is detected **before** execution:

**On-chain**

* Call `cancel_upgrade` as the authority.

**Off-chain**

* Call:

```bash
curl -X POST http://localhost:8080/upgrade/<PROPOSAL_ID>/cancel
```

This marks the proposal as `Cancelled` in the DB.

---

### 3.2 Rollback (After Execution)

If the upgrade is already executed and causes problems:

1. **Pause trading** (at DEX level).
2. **Initiate rollback record** off-chain:

```bash
curl -X POST http://localhost:8080/rollback \
  -H "Content-Type: application/json" \
  -d '{
    "proposal_id":"<PROPOSAL_ID>",
    "reason":"New program caused critical bug"
  }'
```

This:

* inserts a row into `rollbacks`
* updates proposal status to `RolledBack`

3. **Redeploy previous program version** on-chain (manual or CI).
4. **Restore state as needed** (using snapshots / backups).
5. **Communicate** rollback status to users via UI / WS stream.

---

## 4. Notes

* All POST endpoints require `Content-Type: application/json`.
* Backend state is a **mirror** of on-chain state, optimized for analytics and dashboards.
* Actual fund safety is enforced by:

  * on-chain authority checks
  * multisig configuration
  * timelock logic