import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migration.dart';

/// Adds accounting, audit, and settlement tables without rewriting history.
final class MigrationV3AccountingSchema implements Migration {
  const MigrationV3AccountingSchema();

  @override
  int get version => 3;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute(
      'ALTER TABLE sessions ADD COLUMN allow_partial_cash_out INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      'ALTER TABLE sessions ADD COLUMN fee_percent INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE sessions ADD COLUMN fee_min INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE sessions ADD COLUMN fee_max INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE sessions ADD COLUMN stop_when_funded INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute('ALTER TABLE sessions ADD COLUMN current_stage_id TEXT');
    await db.execute(
      'ALTER TABLE app_settings ADD COLUMN onboarding_done INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute('''
CREATE TABLE players (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE session_players (
  session_id TEXT NOT NULL,
  player_id TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  PRIMARY KEY (session_id, player_id)
)
''');
    await db.execute('''
CREATE TABLE stages (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  game_type TEXT NOT NULL,
  limit_type TEXT NOT NULL,
  limit_value INTEGER,
  sort_order INTEGER NOT NULL,
  completed INTEGER NOT NULL DEFAULT 0
)
''');
    await db.execute('''
CREATE TABLE expense_boxes (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  name TEXT NOT NULL,
  target_amount INTEGER NOT NULL,
  currency_code TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  archived INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE ledger_transactions (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  player_id TEXT,
  box_id TEXT,
  category TEXT NOT NULL,
  amount INTEGER NOT NULL,
  currency_code TEXT NOT NULL,
  note TEXT,
  reason TEXT,
  operation_id TEXT NOT NULL UNIQUE,
  reverses_id TEXT,
  created_at TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE expense_allocations (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  box_id TEXT NOT NULL,
  player_id TEXT NOT NULL,
  amount INTEGER NOT NULL,
  created_at TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE audit_events (
  id TEXT PRIMARY KEY,
  session_id TEXT,
  event_type TEXT NOT NULL,
  created_at TEXT NOT NULL,
  actor_label TEXT NOT NULL,
  entity_type TEXT,
  entity_id TEXT,
  details TEXT,
  reason TEXT,
  transaction_id TEXT
)
''');
    await db.execute('''
CREATE TABLE settlements (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  version INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  report_json TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE settlement_lines (
  id TEXT PRIMARY KEY,
  settlement_id TEXT NOT NULL,
  player_id TEXT NOT NULL,
  invested INTEGER NOT NULL,
  cash_out INTEGER NOT NULL,
  expense_adjustment INTEGER NOT NULL,
  net INTEGER NOT NULL
)
''');
  }
}
