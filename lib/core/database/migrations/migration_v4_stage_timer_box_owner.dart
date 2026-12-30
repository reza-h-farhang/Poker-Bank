import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migration.dart';

/// Adds stage start timestamps and expense-box owners.
///
/// Existing rows stay intact. New columns are nullable so prior sessions remain
/// readable without a backfill.
final class MigrationV4StageTimerBoxOwner implements Migration {
  const MigrationV4StageTimerBoxOwner();

  @override
  int get version => 4;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute('ALTER TABLE stages ADD COLUMN started_at TEXT');
    await db.execute(
      'ALTER TABLE expense_boxes ADD COLUMN owner_player_id TEXT',
    );
  }
}
