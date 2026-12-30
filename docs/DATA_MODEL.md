# Data model

## Storage unit

All monetary amounts are signed 64-bit integers in **toman** (`TOMAN`).

## Schema version 4

Existing tables are preserved. Version 3 added the accounting schema. Version 4 adds nullable columns only:

- `stages.started_at` — UTC timestamp when the banker starts a stage. Duration stages use this plus `limit_value` minutes to compute the countdown.
- `expense_boxes.owner_player_id` — optional session player who owns the box. Final allocation can still be split among several players.

Stage `limit_value` is minutes for duration limits and a hand count for hand limits.

Collections live in `ledger_transactions` with category `expense_collection`. This is the durable collection record.

## Integrity

- Money columns are integers.
- Ledger and audit rows are append-only.
- Corrections are reversing transactions plus a replacement entry.
- Migrations never drop historical financial rows.
