-- db/schema.sql

CREATE TABLE IF NOT EXISTS upgrade_proposals (
    id UUID PRIMARY KEY,
    onchain_proposal_pubkey TEXT NOT NULL,
    program_id TEXT NOT NULL,
    new_buffer TEXT NOT NULL,
    description TEXT NOT NULL,
    status TEXT NOT NULL,              -- Proposed, TimelockActive, Executed, Cancelled, RolledBack
    proposed_at TIMESTAMPTZ NOT NULL,
    timelock_until TIMESTAMPTZ NOT NULL,
    executed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS approvals (
    id UUID PRIMARY KEY,
    proposal_id UUID REFERENCES upgrade_proposals(id) ON DELETE CASCADE,
    approver_pubkey TEXT NOT NULL,
    approved_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS migrations (
    id UUID PRIMARY KEY,
    account_pubkey TEXT NOT NULL,
    from_version INT NOT NULL,
    to_version INT NOT NULL,
    migrated BOOLEAN NOT NULL,
    migrated_at TIMESTAMPTZ,
    proposal_id UUID REFERENCES upgrade_proposals(id)
);

CREATE TABLE IF NOT EXISTS rollbacks (
    id UUID PRIMARY KEY,
    proposal_id UUID REFERENCES upgrade_proposals(id),
    reason TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now()
);