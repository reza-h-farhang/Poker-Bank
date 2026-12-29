import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// One forward-only schema change.
///
/// Migrations must preserve existing rows. Never drop or recreate a table that
/// may contain financial history.
abstract interface class Migration {
  /// Schema version produced by this migration.
  int get version;

  /// Applies the change inside the migration transaction.
  Future<void> up(DatabaseExecutor db);
}
