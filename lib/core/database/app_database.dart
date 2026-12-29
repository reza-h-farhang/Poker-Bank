import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migrations/migration.dart';
import 'migrations/migration_runner.dart';
import 'schema.dart';

/// Owns the opened SQLite connection and schema lifecycle.
final class AppDatabase {
  AppDatabase._(this._db, this.path);

  final Database _db;
  final String path;

  Database get database => _db;

  /// Opens [path], creating or migrating the schema as needed.
  ///
  /// Pass [overrideVersion] and [overrideMigrations] only in tests that need
  /// to construct an older schema before proving an upgrade.
  static Future<AppDatabase> open({
    required DatabaseFactory factory,
    required String path,
    int? overrideVersion,
    List<Migration>? overrideMigrations,
  }) async {
    final version = overrideVersion ?? currentSchemaVersion;
    final migrations = overrideMigrations ?? appMigrations;
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, createdVersion) async {
          await database.transaction((txn) async {
            await MigrationRunner.apply(
              txn,
              fromVersion: 0,
              toVersion: createdVersion,
              migrations: migrations,
            );
            await _writeMetadata(txn, createdVersion, create: true);
          });
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          await database.transaction((txn) async {
            await MigrationRunner.apply(
              txn,
              fromVersion: oldVersion,
              toVersion: newVersion,
              migrations: migrations,
            );
            await _writeMetadata(txn, newVersion, create: false);
          });
        },
      ),
    );
    return AppDatabase._(db, path);
  }

  Future<int> readSchemaVersion() async {
    final rows = await _db.query(
      'schema_metadata',
      columns: ['schema_version'],
      where: 'id = 1',
    );
    if (rows.isEmpty) {
      throw StateError('schema_metadata row is missing');
    }
    return rows.single['schema_version']! as int;
  }

  Future<void> close() => _db.close();

  static Future<void> _writeMetadata(
    DatabaseExecutor db,
    int version, {
    required bool create,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    if (create) {
      await db.insert('schema_metadata', {
        'id': 1,
        'schema_version': version,
        'created_at': now,
        'updated_at': now,
      });
      return;
    }
    final updated = await db.update('schema_metadata', {
      'schema_version': version,
      'updated_at': now,
    }, where: 'id = 1');
    if (updated != 1) {
      throw StateError('schema_metadata row is missing during upgrade');
    }
  }
}
