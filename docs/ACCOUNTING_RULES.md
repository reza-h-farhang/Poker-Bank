# Accounting rules

These rules implement the agreed product specification. Open questions from section 15 are resolved here as explicit, documented assumptions so settlement can be implemented without silent guesses.

## Assumptions

1. All amounts are integer toman (`TOMAN`).
2. Expense collections enter an expense fund and are not attributed to a player.
3. A session cannot settle while any box still has a shortfall. The banker must collect more, record coverage, edit the target with a reason, or leave the session unsettled.
4. A fully funded box is allocated at the full box target, including amounts covered from outside the table.
5. Partial cash-outs are allowed when the session setting is on. Final cash-out is the sum of cash-out transactions.
6. Allocations go only to session players.

## Player result

```text
TotalInvested = initial buy-ins + top-ups
TotalCashOut = sum of cash-outs
ExpenseAdjustment = allocations assigned to the player
PlayerNet = TotalCashOut - TotalInvested + ExpenseAdjustment
```

## Reconciliation

```text
tableResidual = TotalInvested - TotalCashOut - Collections
unexplained = sum(PlayerNet) - Coverage
```

This is the spec equation with retained non-player fund equal to zero and external adjustments equal to coverage.

Settlement is blocked unless unexplained difference, table residual, unfunded amount, and unallocated amount are all zero and every invested player has a cash-out.

## Ledger

Transactions are append-only. Corrections are reversing entries. Duplicate `operation_id` values are rejected.
