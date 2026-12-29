import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/database/schema.dart';
import 'package:poker_bank/core/money/currency.dart';
import 'package:poker_bank/core/money/money.dart';
import 'package:poker_bank/features/sessions/data/sqlite_session_repository.dart';
import 'package:poker_bank/features/sessions/domain/poker_session.dart';
import 'package:poker_bank/features/sessions/domain/session_status.dart';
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

  test('opens a new database and records the schema version', () async {
    final database = await openTestDatabase(directory: directory);
    addTearDown(database.close);

    expect(await database.readSchemaVersion(), currentSchemaVersion);
    expect(await database.database.getVersion(), currentSchemaVersion);
  });

  test('stores a sample session locally', () async {
    final database = await openTestDatabase(directory: directory);
    addTearDown(database.close);
    final repository = SqliteSessionRepository(database.database);
    final now = DateTime.utc(2026, 12, 29, 12);
    final session = PokerSession(
      id: 'session-1',
      title: 'Sample session',
      status: SessionStatus.draft,
      buyInUnit: const Money(500000, currency: Currency.toman),
      currency: Currency.toman,
      createdAt: now,
      updatedAt: now,
      revision: 1,
    );

    await repository.insert(session);
    final loaded = await repository.findById('session-1');

    expect(loaded, isNotNull);
    expect(loaded!.buyInUnit.amount, 500000);
    expect(loaded.currency, Currency.toman);
    expect(loaded.status, SessionStatus.draft);
  });
}
