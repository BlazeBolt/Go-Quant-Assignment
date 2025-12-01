# ✅ **api.md**

````md
# API Documentation

Base URL: `http://localhost:8080`

---

# Health

## `GET /health`

Simple health check.

**Response**
```json
{ "status": "ok" }
````

---

# Upgrade Management API

## `POST /upgrade/propose`

Create a new upgrade proposal.

**Request**

```json
{
  "new_program_buffer": "PubkeyOfNewBuffer",
  "description": "Upgrade to v2.0.0 with risk engine fixes"
}
```

**Response**

```json
{
  "id": "uuid-of-proposal"
}
```

---

## `GET /upgrade/proposals`

List all upgrade proposals.

**Response**

```json
[
  {
    "id": "uuid",
    "status": "Proposed",
    "description": "Upgrade …",
    "proposed_at": "2025-12-01T12:34:56Z",
    "timelock_until": "2025-12-03T12:34:56Z",
    "executed_at": null
  }
]
```

---

## `GET /upgrade/:id/status`

Fetch the current status of a proposal.

**Response**

```json
{
  "id": "uuid",
  "status": "TimelockActive",
  "proposed_at": "...",
  "timelock_until": "...",
  "executed_at": null
}
```

---

## `POST /upgrade/:id/approve`

Record a multisig approval.

**Request**

```json
{
  "approver_pubkey": "Member1"
}
```

**Response**

```json
{
  "approvals_count": 3,
  "status": "TimelockActive"
}
```

The proposal enters `"TimelockActive"` once approvals reach threshold (3/5 in this demo).

---

## `POST /upgrade/:id/execute`

Execute the upgrade (timelock must have expired).

**Success Response**

```json
{
  "message": "Upgrade executed (off-chain record updated)"
}
```

**Error Responses**

* `400` – invalid status or timelock not completed
* `404` – proposal not found

---

## `POST /upgrade/:id/cancel`

Cancel a proposal before it is executed.

**Response**

```json
{ "message": "Proposal cancelled" }
```

---

# Rollback API

(Used when the new program version is faulty.)

## `POST /rollback`

Trigger a rollback and store the event.

**Request**

```json
{
  "proposal_id": "uuid-of-proposal",
  "reason": "New program caused critical bug"
}
```

**Response**

```json
{
  "id": "rollback-event-uuid"
}
```

This also updates the proposal status to `"RolledBack"`.

---

# Migration API

## `POST /migration/start`

Start a migration batch.

**Request**

```json
{
  "proposal_id": "uuid-or-null",
  "accounts": ["Acc1", "Acc2", "Acc3"],
  "from_version": 1,
  "to_version": 2
}
```

**Response**

```json
{
  "total_accounts": 3
}
```

---

## `GET /migration/progress`

Query migration progress.

**Example**

```
GET /migration/progress?proposal_id=<uuid>
```

**Response**

```json
{
  "total_accounts": 3,
  "migrated_accounts": 0,
  "progress": 0.0
}
```

`progress` is a float between `0.0` and `1.0`.

---

# WebSocket Events

## `GET /events` (WebSocket)

Upgrade to a WebSocket connection for receiving live protocol events.

### On Connect

```
"connected to upgrade-events stream (stub)"
```

### On Client Message `"ping"`

```
"pong"
```

### In a full implementation this channel streams:

* `proposal_created`
* `proposal_approved`
* `timelock_started`
* `upgrade_executed`
* `rollback_triggered`
* `migration_progress`

---

# Content-Type Requirements

All POST requests **must use**:

```
Content-Type: application/json
```

---

# Status Codes

* **200** success
* **400** invalid input or wrong state
* **404** missing proposal / missing rollback entry
* **500** internal error

---

# Notes

This backend mirrors the lifecycle of a Solana upgrade process.
On-chain upgrade execution is represented by state transitions and events.

```