import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/errors/domain_exception.dart';
import 'package:poker_bank/features/sessions/application/bank_service.dart';
import 'package:poker_bank/features/stages/domain/stage.dart';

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
    'creates profiles, selects them, and stores stage and box owner',
    () async {
      final database = await openTestDatabase(directory: directory);
      addTearDown(database.close);
      final bank = BankService(database);
      final ali = await bank.createPlayer('Ali');
      final sara = await bank.createPlayer('Sara');
      await expectLater(
        bank.createPlayer('ali'),
        throwsA(isA<ValidationException>()),
      );
      await bank.updatePlayer(ali.id, 'Ali Reza');
      final session = await bank.createSession(
        title: 'Friday',
        buyInUnit: 500000,
        playerIds: [ali.id, sara.id],
        stages: const [
          (game: GameType.holdem, limit: StageLimitType.duration, value: 40),
          (game: GameType.omaha, limit: StageLimitType.duration, value: 40),
        ],
        boxes: [(name: 'Venue', target: 1000000, ownerPlayerId: ali.id)],
      );
      var snapshot = await bank.load(session.id);
      expect(snapshot.players.map((player) => player.name), [
        'Ali Reza',
        'Sara',
      ]);
      expect(snapshot.stages, hasLength(2));
      expect(snapshot.stages.first.limitValue, 40);
      expect(snapshot.boxes.single.ownerPlayerId, ali.id);

      await bank.startSession(session.id);
      snapshot = await bank.load(session.id);
      expect(snapshot.boxes.single.ownerPlayerId, ali.id);
      await expectLater(
        bank.startStage(session.id, snapshot.stages[1].id),
        throwsA(isA<ValidationException>()),
      );
      await bank.startStage(session.id, snapshot.stages[0].id);
      snapshot = await bank.load(session.id);
      expect(snapshot.stages[0].isStarted, isTrue);
      await bank.setStageCompleted(session.id, snapshot.stages[0].id, true);
      await bank.startStage(session.id, snapshot.stages[1].id);
      await bank.setStageCompleted(session.id, snapshot.stages[1].id, true);
      snapshot = await bank.load(session.id);
      expect(snapshot.stages.every((stage) => stage.completed), isTrue);
    },
  );

  test('replaces a mistaken buy-in with a reversing entry', () async {
    final database = await openTestDatabase(directory: directory);
    addTearDown(database.close);
    final bank = BankService(database);
    final session = await bank.createSession(
      buyInUnit: 500000,
      playerNames: const ['Ali'],
    );
    await bank.startSession(session.id);
    var snapshot = await bank.load(session.id);
    final ali = snapshot.players.single.playerId;
    await bank.recordBuyIn(
      sessionId: session.id,
      playerId: ali,
      amount: 500000,
    );
    snapshot = await bank.load(session.id);
    final buyIn = snapshot.ledger.single;
    await bank.replaceLedgerAmount(
      sessionId: session.id,
      transactionId: buyIn.id,
      newAmount: 1000000,
      reason: 'typed the wrong stack',
    );
    snapshot = await bank.load(session.id);
    expect(snapshot.playerTotals.single.invested.amount, 1000000);
    expect(snapshot.ledger, hasLength(3));
  });
}
