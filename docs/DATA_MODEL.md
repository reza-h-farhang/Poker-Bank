# Data model

## Storage unit

All monetary amounts are signed 64-bit integers in **toman** (`TOMAN`).

## Schema version 3

Existing Phase 1 tables are preserved. Version 3 adds:

- session fee policy and cash-out settings
- `players`, `session_players`, `stages`
- `expense_boxes`, `expense_allocations`
- `ledger_transactions` as the append-only money log, including collections and coverage
- `audit_events`
- `settlements`, `settlement_lines`

Collections live in `ledger_transactions` with category `expense_collection`. This is the durable collection record.

## Integrity

- Money columns are integers.
- Ledger and audit rows are append-only.
- Corrections are reversing transactions.
- Migrations never drop historical financial rows.
