import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migration.dart';

/// Applies pending [Migration]s in version order.
abstract final class MigrationRunner {
  static Future<void> apply(
    DatabaseExecutor db, {
    required int fromVersion,
    required int toVersion,
    required List<Migration> migrations,
  }) async {
    _validate(migrations, toVersion);
    for (final migration in migrations) {
      if (migration.version > fromVersion && migration.version <= toVersion) {
        await migration.up(db);
      }
    }
  }

  static void _validate(List<Migration> migrations, int toVersion) {
    for (var index = 0; index < migrations.length; index++) {
      final expected = index + 1;
      if (migrations[index].version != expected) {
        throw StateError(
          'Migrations must be contiguous starting at 1; '
          'expected version $expected, found ${migrations[index].version}',
        );
      }
    }
    if (migrations.isEmpty || migrations.last.version != toVersion) {
      throw StateError(
        'The last migration must produce schema version $toVersion',
      );
    }
  }
}
