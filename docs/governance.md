# Governance Model

## Participants

- **Multisig members** – a fixed set of Pubkeys stored in `MultisigConfig`.
- **Upgrade authority** – the account allowed to execute/cancel upgrades (often the multisig PDA).
- **DEX users** – passive stakeholders; timelock gives them time to exit.

## Proposal Lifecycle (On-chain)

1. `initialize_multisig`
   - Configure `members`, `threshold`, `upgrade_authority`.
   - Example: 5 members, threshold 3 (3-of-5 multisig).

2. `propose_upgrade`
   - Anyone allowed by governance (e.g., a dev council account) can create an `UpgradeProposal`.
   - Fields:
     - `new_buffer` – Pubkey of program buffer with new code.
     - `description` – human-readable description (release notes).
     - `timelock_until` – at least `proposed_at + 48h`.

3. `approve_upgrade`
   - Only `members` of the multisig can approve.
   - Approvals are deduplicated (no double voting).
   - Once approvals count ≥ `approval_threshold`, status changes to `TimelockActive`.

4. Timelock rationale
   - Minimum 48 hours.
   - Gives users time to:
     - Review proposal.
     - Exit positions or withdraw funds if they disagree.
   - Also gives auditors time to quickly re-check the diff.

5. `execute_upgrade`
   - Can only be called by `upgrade_state.authority`.
   - Checks:
     - Status is `TimelockActive`.
     - `Clock::get().unix_timestamp >= timelock_until`.
   - In a production system this would CPI into Solana’s BPF upgradeable loader.

6. `cancel_upgrade`
   - Emergency path.
   - Only authority can cancel.
   - Allowed only before execution.
   - Off-chain system updates DB status and notifies via WebSocket.

## Off-chain Governance Mirror

The backend stores:

- Proposal rows with status.
- Approvals rows with who and when.
- Off-chain status transitions that mirror on-chain state (for UIs, dashboards).

This creates a rich, queryable history without bloating on-chain accounts.