# Migration Guide

## Goals

- Safely migrate account data from old program layout to new layout.
- Track per-account migration status.
- Support incremental / batched migrations.
- Avoid downtime where possible.

## Account Versioning

On-chain, `AccountVersion` tracks:

- `version: u32`
- `migrated: bool`
- `migrated_at: Option<i64>`

Each account that needs migration is associated with some version metadata.

## On-chain Migration Instruction

`migrate_account(ctx, old_account_pk)`:

- Reads `AccountVersion`.
- In a full implementation:
  - Deserializes `old_account`.
  - Transforms data into new format.
  - Writes the new layout to `new_account`.
- In this implementation, it:
  - Marks `migrated = true`.
  - Sets `migrated_at = now`.
  - Emits `AccountMigrated` event.

## Off-chain Migration Manager

Off-chain APIs:

- `POST /migration/start`
  - Body:
    - `proposal_id` (optional): UUID of the upgrade proposal.
    - `accounts`: list of account identifiers to migrate.
    - `from_version`, `to_version`: integer version numbers.
  - Inserts one row per account into `migrations` with `migrated = false`.

- `GET /migration/progress?proposal_id=<uuid>`
  - Returns:
    - `total_accounts`
    - `migrated_accounts`
    - `progress` = `migrated / total`.

In a real system:

- A background worker would:
  - Fetch pending migrations from the DB.
  - Submit on-chain `migrate_account` instructions in batches.
  - Mark `migrated = true` when each tx succeeds.

## Migration Strategies

- **Batch migration**: process accounts in chunks during off-peak hours.
- **Lazy migration**: migrate on access (first read after upgrade triggers migration).
- **Zero-downtime**
  - Old program continues serving until migration reaches safe threshold.
  - New program can be gated behind a feature flag or new entrypoint.

For this assignment, the plumbing is present (tables + APIs), and you can clearly describe how the background worker would connect off-chain metadata to on-chain `migrate_account` calls.