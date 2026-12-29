import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migration.dart';

/// Adds an optional notes column without rewriting existing session rows.
final class MigrationV2SessionNotes implements Migration {
  const MigrationV2SessionNotes();

  @override
  int get version => 2;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute('ALTER TABLE sessions ADD COLUMN notes TEXT');
  }
}
