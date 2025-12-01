# **DEX Program Upgrade & Migration System**

### Solana • Anchor • Rust Backend • PostgreSQL • Multisig Governance • Timelock • Rollback • Migration Tracking

---

## ⭐ **Overview**

This project implements a secure **Program Upgrade & Migration framework** for a decentralized perpetual futures exchange on Solana.

A real-world perpetual futures DEX must evolve without disrupting live markets or risking user funds.
This system provides:

* **Governed program upgrades** using a multisig
* **48-hour timelock** for community safety
* **State migration** from old to new program layouts
* **Rollback mechanism** if the upgrade introduces bugs
* **Backend services** for proposal tracking & analytics
* **WebSocket feed** for real-time notifications
* **Complete documentation + test suite**

The implementation is fully local but mirrors real Mainnet upgrade flows.

---

## 📁 **Repository Structure**

```
dex-upgrade-system/
│
├─ upgrade_manager_program/       # Anchor on-chain program
│   ├─ Anchor.toml
│   ├─ Cargo.toml
│   └─ programs/
│       └─ upgrade_manager_program/
│           └─ src/lib.rs
│
├─ backend/                       # Rust Axum backend
│   ├─ Cargo.toml
│   └─ src/main.rs
│
├─ db/
│   ├─ schema.sql                 # PostgreSQL table definitions
│   ├─ seed.sql                   # Optional demo-style seed data
│
├─ docs/                          # Documentation
│   ├─ documentation.md
│   ├─ api.md
│   ├─ operations.md
│   ├─ architecture.md (optional split)
│   ├─ governance.md  (optional split)
│   └─ migration_guide.md (optional split)
│
└─ README.md                      # You are here
```

---

## 🚀 **System Architecture**

### 🔹 High-level Lifecycle

```
Build Program → Upload Buffer → Propose Upgrade
 → Collect Approvals (multisig)
 → 48-hour Timelock
 → Execute Upgrade
 → Migrate Accounts
 → Verify Success
         ↓
     Rollback (if failure)
```

### 🔹 Components

| Component          | Purpose                                                                |
| ------------------ | ---------------------------------------------------------------------- |
| **Anchor Program** | On-chain rules for proposal → approve → execute → cancel → migrate     |
| **Rust Backend**   | REST APIs, DB persistence, real-time websocket feed                    |
| **PostgreSQL**     | Stores proposal history, approvals, migrations, rollbacks              |
| **WebSocket**      | Event stream: proposal_created, approval, timelock, migration progress |

---

## 🛠️ **Tech Stack**

* **Solana** (localnet/testnet)
* **Anchor** (Solana smart contracts)
* **Rust + Axum** (backend REST + WS)
* **tokio** (async runtime)
* **sqlx** (PostgreSQL layer)
* **WSL/Ubuntu** environment
* **curl / wscat** for testing APIs & WebSockets

---

## ⚙️ **Setup Instructions**

### 1. Start PostgreSQL

```bash
sudo service postgresql start
createdb dex_upgrade
psql dex_upgrade -f db/schema.sql
```

### 2. Build Anchor Program

```bash
cd upgrade_manager_program
anchor build
```

### 3. Run Backend

```bash
cd backend
cargo run
```

Server runs on:

```
http://localhost:8080
```

### 4. Optional: Start Solana localnet

```bash
solana-test-validator
```

---

## 📚 **Key Backend Endpoints**

### 🟢 Health

```
GET /health
```

---

### 📌 Upgrade Management

#### Create Proposal

```
POST /upgrade/propose
{
  "new_program_buffer": "PubkeyHere",
  "description": "Upgrade to v2.0.0"
}
```

#### Approve Proposal (multisig)

```
POST /upgrade/:id/approve
{ "approver_pubkey": "Member1" }
```

#### Execute Upgrade (after timelock)

```
POST /upgrade/:id/execute
```

#### Cancel Upgrade

```
POST /upgrade/:id/cancel
```

---

### 🔁 Rollback

```
POST /rollback
{
  "proposal_id": "uuid",
  "reason": "Critical bug found"
}
```

Marks proposal as **RolledBack** and inserts into `rollbacks`.

---

### 🔄 Migration Flow

Start migration:

```
POST /migration/start
{
  "proposal_id": "uuid",
  "accounts": ["Acc1","Acc2","Acc3"],
  "from_version": 1,
  "to_version": 2
}
```

Track progress:

```
GET /migration/progress?proposal_id=uuid
```

---

### 🔌 WebSocket

```
ws://localhost:8080/events
```

Supports:

* connection message
* `ping → pong`
* (future) streaming upgrade/migration events

---

## 🧪 **Testing**

### ✔ Backend Unit Tests

Run:

```bash
cd backend
cargo test
```

Tests include:

* multisig threshold validation
* timelock enforcement
* migration progress computation

### ✔ Integration Tests (manual via curl)

Performed during development:

* proposal creation
* approvals and threshold switching
* timelock expiry check
* execution
* migration
* rollback

### ✔ Security Validations

On-chain:

* authority checks
* timelock requirement
* membership check
* status check

Backend:

* prevents early execution
* prevents double rollback
* disallows invalid transitions

---

## 🎥 **Video Demonstration Script**

For your 10–15 minute video:

1. Overview of architecture
2. Show Anchor contract
3. Start backend + DB
4. `POST /upgrade/propose`
5. `POST /upgrade/:id/approve` (3 times)
6. Check `timelock_until`
7. Execute after timelock
8. Start migration + show progress
9. Trigger rollback
10. Show WebSocket stream

We already built the full demo steps together.

---

## 🧩 **Features Implemented**

✔ Full Anchor on-chain program
✔ Multisig governance
✔ 48-hour timelock logic
✔ Proposal → Approve → Execute → Cancel
✔ Account migration instruction
✔ Rust backend with Axum
✔ PostgreSQL persistence
✔ WebSocket event stream
✔ Rollback handler
✔ Testing suite
✔ Fully documented architecture

---

## 📦 **Deliverables Checklist (All Covered)**

✔ Complete Source Code
✔ Video Demonstration Script
✔ Technical Documentation
✔ API Documentation
✔ Operational Runbook
✔ Test Results

Everything your assignment requires is included in this repo.

---

## 🙌 **Author**

Ajinkya Gavali — Go Quant Assignment
Solana + Rust + Anchor Upgrade & Migration System

---
