import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:poker_bank/core/database/app_database.dart';
import 'package:poker_bank/core/database/migrations/migration_v1_initial_schema.dart';
import 'package:poker_bank/core/database/schema.dart';
import 'package:poker_bank/core/money/currency.dart';
import 'package:poker_bank/core/money/money.dart';
import 'package:poker_bank/features/sessions/data/sqlite_session_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_database.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await createTempDbDir();
  });

  tearDown(() async {
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  });

  test('upgrades schema v1 to v2 without losing sample session data', () async {
    final v1 = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: p.join(directory.path, 'poker_bank.db'),
      overrideVersion: 1,
      overrideMigrations: const [MigrationV1InitialSchema()],
    );
    final now = DateTime.utc(2026, 1, 2, 3, 4, 5).toIso8601String();
    await v1.database.insert('sessions', {
      'id': 'legacy-session',
      'title': 'Legacy night',
      'status': 'draft',
      'buy_in_unit': 500000,
      'currency_code': 'TOMAN',
      'created_at': now,
      'updated_at': now,
      'revision': 1,
    });
    expect(await v1.readSchemaVersion(), 1);
    await v1.close();

    final upgraded = await openTestDatabase(directory: directory);
    addTearDown(upgraded.close);

    expect(await upgraded.readSchemaVersion(), currentSchemaVersion);
    final repository = SqliteSessionRepository(upgraded.database);
    final session = await repository.findById('legacy-session');
    expect(session, isNotNull);
    expect(session!.title, 'Legacy night');
    expect(session.buyInUnit, const Money(500000, currency: Currency.toman));
    expect(session.notes, isNull);

    final columns = await upgraded.database.rawQuery(
      'PRAGMA table_info(sessions)',
    );
    expect(columns.map((row) => row['name']), contains('notes'));

    final stageColumns = await upgraded.database.rawQuery(
      'PRAGMA table_info(stages)',
    );
    expect(stageColumns.map((row) => row['name']), contains('started_at'));
    final boxColumns = await upgraded.database.rawQuery(
      'PRAGMA table_info(expense_boxes)',
    );
    expect(boxColumns.map((row) => row['name']), contains('owner_player_id'));
  });
}
