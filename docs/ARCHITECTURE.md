# Architecture

Poker Bank is a local-first Flutter application.

## Layers

```text
lib/
  app/                 bootstrap, Riverpod wiring, shell
  core/                money, database, backup, theme, localization
  features/            sessions, players, expenses, settlement, settings
  shared/              formatting and form helpers
```

Domain and accounting code do not import Flutter widgets. `BankService` is the write boundary. SQLite access stays behind that service and the settings repository.

## Accounting

See [ACCOUNTING_RULES.md](ACCOUNTING_RULES.md). Settlement uses integer toman and the documented cash-flow identity:

```text
sum(PlayerNet) - Coverage == 0
```

## Persistence

Schema version 3 adds players, stages, expense boxes, ledger, allocations, audit events, and settlement versions. Version 4 adds stage start times and expense-box owners. Migrations are additive.

Backup writes a versioned `.pbank` ZIP containing the SQLite file, manifest, and checksum. Restore validates the archive, writes a pre-restore copy, then replaces the live database.
