# Program Upgrade & Migration System – Architecture

## Overview

This system provides safe, controlled upgrades for a perpetual futures DEX on Solana. It combines:

- An Anchor on-chain program for upgrade governance, timelock, and migration metadata.
- A Rust backend service for orchestration, APIs, and audit history.
- A PostgreSQL database for proposals, approvals, migrations, and rollbacks.

## Components

### 1. On-chain (Anchor Program)

**Program:** `upgrade_manager_program`

Key responsibilities:

- Store upgrade proposals (`UpgradeProposal` account).
- Enforce multisig-based approvals (`MultisigConfig`).
- Enforce a minimum 48h timelock (`ProgramUpgradeState`).
- Mark upgrades as executed / cancelled.
- Track per-account migration state (`AccountVersion`).
- Emit events (`UpgradeProposed`, `UpgradeApproved`, `UpgradeExecuted`, `UpgradeCancelled`, `AccountMigrated`).

Core instructions:

- `initialize_multisig` – sets members, threshold, and upgrade authority.
- `initialize_upgrade_state` – configures global timelock + authority.
- `propose_upgrade` – creates a proposal pointing to a program buffer.
- `approve_upgrade` – only multisig members can approve, tracked on-chain.
- `execute_upgrade` – enforces timelock and marks proposal as executed.
- `cancel_upgrade` – emergency cancellation before execution.
- `migrate_account` – marks `AccountVersion` as migrated.

### 2. Off-chain (Rust Backend)

**Binary:** `backend`

Built on:

- `axum` (HTTP + WebSocket)
- `sqlx` (PostgreSQL)
- `tokio` (async runtime)

Responsibilities:

- Expose REST APIs for proposing, approving, executing, cancelling upgrades.
- Store human-readable audit trail in PostgreSQL.
- Manage migration batches and track progress.
- Provide WebSocket stream for UI / monitoring.

Key endpoints:

- `POST /upgrade/propose`
- `GET /upgrade/proposals`
- `GET /upgrade/:id/status`
- `POST /upgrade/:id/approve`
- `POST /upgrade/:id/execute`
- `POST /upgrade/:id/cancel`
- `POST /migration/start`
- `GET /migration/progress`
- `GET /events` (WebSocket)

### 3. Database (PostgreSQL)

Tables:

- `upgrade_proposals` – one row per proposal, with status and timelock.
- `approvals` – who approved which proposal and when.
- `migrations` – per-account migration state and versions.
- `rollbacks` – rollback events with reason and timestamp.

## Upgrade Flow (High-level)

1. Developer uploads new program to Solana buffer.
2. Governance proposes upgrade (`propose_upgrade` on-chain + `/upgrade/propose` API).
3. Multisig members approve on-chain (`approve_upgrade`) and off-chain (`/upgrade/:id/approve`).
4. Once threshold reached, proposal moves to `TimelockActive`.
5. After 48 hours, authority calls `execute_upgrade` on-chain and `/upgrade/:id/execute` off-chain.
6. `MigrationManager` runs `migrate_account` for affected accounts; progress tracked via `migrations` table and `/migration/progress`.
7. If anything goes wrong, authority can call `cancel_upgrade` or initiate rollback procedure.