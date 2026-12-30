import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/backup/backup_service.dart';
import 'package:poker_bank/core/database/schema.dart';
import 'package:poker_bank/core/errors/domain_exception.dart';
import 'package:poker_bank/features/sessions/application/bank_service.dart';
import 'package:poker_bank/features/sessions/domain/session_status.dart';

import '../../helpers/test_database.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await createTempDbDir();
  });

  tearDown(() async {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  test(
    'runs a session from draft to settlement and keeps audit history',
    () async {
      final database = await openTestDatabase(directory: directory);
      addTearDown(database.close);
      final bank = BankService(database);
      final session = await bank.createSession(
        title: 'Friday',
        buyInUnit: 500000,
        playerNames: const ['Ali', 'Sara'],
        boxes: const [(name: 'Venue', target: 200000, ownerPlayerId: null)],
      );
      await bank.startSession(session.id);
      var snapshot = await bank.load(session.id);
      final ali = snapshot.players[0].playerId;
      final sara = snapshot.players[1].playerId;
      final boxId = snapshot.boxes.single.id;
      await bank.recordBuyIn(
        sessionId: session.id,
        playerId: ali,
        amount: 500000,
      );
      await bank.recordBuyIn(
        sessionId: session.id,
        playerId: sara,
        amount: 500000,
      );
      await bank.recordBuyIn(
        sessionId: session.id,
        playerId: ali,
        amount: 500000,
        operationId: 'top-up-1',
      );
      await expectLater(
        bank.recordBuyIn(
          sessionId: session.id,
          playerId: ali,
          amount: 500000,
          operationId: 'top-up-1',
        ),
        throwsA(isA<ValidationException>()),
      );
      await bank.collectExpense(
        sessionId: session.id,
        boxId: boxId,
        amount: 200000,
      );
      await bank.recordCashOut(
        sessionId: session.id,
        playerId: ali,
        amount: 1000000,
      );
      await bank.recordCashOut(
        sessionId: session.id,
        playerId: sara,
        amount: 300000,
      );
      await bank.markReview(session.id);
      await bank.allocateBox(
        sessionId: session.id,
        boxId: boxId,
        amountsByPlayer: {ali: 0, sara: 200000},
      );
      snapshot = await bank.load(session.id);
      expect(snapshot.reconciliation.canSettle, isTrue);
      await bank.settle(session.id);
      snapshot = await bank.load(session.id);
      expect(snapshot.session.status, SessionStatus.settled);
      expect(snapshot.settlements, hasLength(1));
      expect(snapshot.audit, isNotEmpty);
      await expectLater(
        bank.recordCashOut(sessionId: session.id, playerId: ali, amount: 1),
        throwsA(isA<ValidationException>()),
      );
    },
  );

  test('backup round trip preserves a session', () async {
    final database = await openTestDatabase(directory: directory);
    final bank = BankService(database);
    final session = await bank.createSession(
      title: 'Backup night',
      buyInUnit: 500000,
      playerNames: const ['Ali'],
    );
    await database.close();

    final backup = BackupService(
      databasePath: database.path,
      schemaVersion: currentSchemaVersion,
    );
    final file = await backup.exportTo(directory);
    await File(database.path).delete();
    await backup.restore(file, backupDirectory: directory);

    final restored = await openTestDatabase(directory: directory);
    addTearDown(restored.close);
    final loaded = await BankService(restored).load(session.id);
    expect(loaded.session.title, 'Backup night');
    expect(loaded.players.single.name, 'Ali');
  });

  test('corrupt backup is rejected and live data stays intact', () async {
    final database = await openTestDatabase(directory: directory);
    addTearDown(database.close);
    final bank = BankService(database);
    await bank.createSession(buyInUnit: 500000, playerNames: const ['Ali']);
    final corrupt = File('${directory.path}/bad.pbank')
      ..writeAsBytesSync(const [1, 2, 3]);
    final backup = BackupService(
      databasePath: database.path,
      schemaVersion: currentSchemaVersion,
    );
    await expectLater(
      backup.restore(corrupt, backupDirectory: directory),
      throwsA(isA<ValidationException>()),
    );
    expect(await bank.listSessions(), hasLength(1));
  });
}
