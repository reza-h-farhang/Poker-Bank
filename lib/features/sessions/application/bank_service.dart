import 'dart:convert';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../../core/audit/audit_event.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/domain_exception.dart';
import '../../../core/money/buy_in_validator.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../../core/utils/app_datetime.dart';
import '../../expenses/domain/expense_allocation.dart';
import '../../expenses/domain/expense_box.dart';
import '../../players/domain/player.dart';
import '../../settlement/domain/accounting.dart';
import '../../settlement/domain/settlement.dart';
import '../../stages/domain/stage.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../data/sqlite_session_repository.dart';
import '../domain/poker_session.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';

/// Application service for session, ledger, settlement, and audit writes.
final class BankService {
  BankService(this._appDatabase);

  final AppDatabase _appDatabase;
  static const _uuid = Uuid();
  static const actorLabel = 'banker';

  Database get _db => _appDatabase.database;

  Future<List<PokerSession>> listSessions() =>
      SqliteSessionRepository(_db).listAll();

  Future<List<Player>> listPlayers() async {
    final rows = await _db.query('players', orderBy: 'name COLLATE NOCASE');
    return [
      for (final row in rows)
        Player(
          id: row['id']! as String,
          name: row['name']! as String,
          createdAt: parseStoredUtc(row['created_at']! as String),
          updatedAt: parseStoredUtc(row['updated_at']! as String),
        ),
    ];
  }

  Future<Player> createPlayer(String name) async {
    final trimmed = _requirePlayerName(name);
    await _ensureUniquePlayerName(trimmed);
    final now = DateTime.now().toUtc();
    final player = Player(
      id: _uuid.v4(),
      name: trimmed,
      createdAt: now,
      updatedAt: now,
    );
    await _db.insert('players', {
      'id': player.id,
      'name': player.name,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });
    await _db.insert('audit_events', {
      'id': _uuid.v4(),
      'session_id': null,
      'event_type': 'player_created',
      'created_at': now.toIso8601String(),
      'actor_label': actorLabel,
      'entity_type': 'player',
      'entity_id': player.id,
      'details': player.name,
      'reason': null,
      'transaction_id': null,
    });
    return player;
  }

  Future<Player> updatePlayer(String playerId, String name) async {
    final trimmed = _requirePlayerName(name);
    await _ensureUniquePlayerName(trimmed, exceptId: playerId);
    final now = DateTime.now().toUtc();
    final updated = await _db.update(
      'players',
      {'name': trimmed, 'updated_at': now.toIso8601String()},
      where: 'id = ?',
      whereArgs: [playerId],
    );
    if (updated != 1) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Player not found',
      );
    }
    await _db.insert('audit_events', {
      'id': _uuid.v4(),
      'session_id': null,
      'event_type': 'player_renamed',
      'created_at': now.toIso8601String(),
      'actor_label': actorLabel,
      'entity_type': 'player',
      'entity_id': playerId,
      'details': trimmed,
      'reason': null,
      'transaction_id': null,
    });
    final rows = await _db.query(
      'players',
      where: 'id = ?',
      whereArgs: [playerId],
      limit: 1,
    );
    return Player(
      id: rows.single['id']! as String,
      name: rows.single['name']! as String,
      createdAt: parseStoredUtc(rows.single['created_at']! as String),
      updatedAt: parseStoredUtc(rows.single['updated_at']! as String),
    );
  }

  Future<SessionSnapshot> load(String sessionId) async {
    final session = await SqliteSessionRepository(_db).findById(sessionId);
    if (session == null) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Session not found',
      );
    }
    final players = await _sessionPlayers(sessionId);
    final stages = await _stages(sessionId);
    final boxes = await _boxes(sessionId, session.currency);
    final ledger = await _ledger(sessionId, session.currency);
    final allocations = await _allocations(sessionId, session.currency);
    final audit = await _audit(sessionId);
    final settlements = await _settlements(sessionId);
    return SessionSnapshot(
      session: session,
      players: players,
      stages: stages,
      boxes: boxes,
      ledger: ledger,
      allocations: allocations,
      audit: audit,
      settlements: settlements,
      playerTotals: Accounting.playerTotals(
        players: players,
        ledger: ledger,
        allocations: allocations,
      ),
      boxFunding: Accounting.boxFunding(
        boxes: boxes,
        ledger: ledger,
        allocations: allocations,
      ),
      reconciliation: Accounting.reconcile(
        players: players,
        boxes: boxes,
        ledger: ledger,
        allocations: allocations,
      ),
    );
  }

  Future<PokerSession> createSession({
    String? title,
    required int buyInUnit,
    List<String> playerNames = const [],
    List<String> playerIds = const [],
    List<({GameType game, StageLimitType limit, int? value})> stages = const [],
    List<({String name, int target, String? ownerPlayerId})> boxes = const [],
    int feePercent = 0,
    int feeMin = 0,
    int feeMax = 0,
    bool stopWhenFunded = true,
    bool allowPartialCashOut = true,
  }) async {
    const currency = Currency.toman;
    final unit = Money(buyInUnit, currency: currency);
    BuyInValidator.validateUnit(unit);
    final now = DateTime.now().toUtc();
    final session = PokerSession(
      id: _uuid.v4(),
      title: title?.trim().isEmpty ?? true ? null : title!.trim(),
      status: SessionStatus.draft,
      buyInUnit: unit,
      currency: currency,
      allowPartialCashOut: allowPartialCashOut,
      feePercent: feePercent,
      feeMin: feeMin,
      feeMax: feeMax,
      stopWhenFunded: stopWhenFunded,
      createdAt: now,
      updatedAt: now,
      revision: 1,
    );
    await _db.transaction((txn) async {
      await txn.insert('sessions', sessionToRow(session));
      var sortOrder = 0;
      final attachedIds = <String>{};
      for (final playerId in playerIds) {
        await _attachExistingPlayer(txn, session.id, playerId, sortOrder);
        attachedIds.add(playerId);
        sortOrder += 1;
      }
      for (final name in playerNames) {
        final playerId = await _attachPlayer(
          txn,
          session.id,
          name,
          sortOrder,
          now,
        );
        attachedIds.add(playerId);
        sortOrder += 1;
      }
      for (var i = 0; i < stages.length; i++) {
        final stage = stages[i];
        _validateStage(stage.limit, stage.value);
        await txn.insert('stages', {
          'id': _uuid.v4(),
          'session_id': session.id,
          'game_type': stage.game.storageValue,
          'limit_type': stage.limit.storageValue,
          'limit_value': stage.limit == StageLimitType.none
              ? null
              : stage.value,
          'sort_order': i,
          'completed': 0,
          'started_at': null,
        });
      }
      for (var i = 0; i < boxes.length; i++) {
        final box = boxes[i];
        if (box.name.trim().isEmpty) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Expense box name is required',
          );
        }
        if (box.target <= 0) {
          throw const ValidationException(
            DomainErrorCode.nonPositiveAmount,
            'Expense target must be positive',
          );
        }
        if (box.ownerPlayerId != null &&
            !attachedIds.contains(box.ownerPlayerId)) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Box owner must be a session player',
          );
        }
        await txn.insert('expense_boxes', {
          'id': _uuid.v4(),
          'session_id': session.id,
          'name': box.name.trim(),
          'target_amount': box.target,
          'currency_code': currency.code,
          'sort_order': i,
          'archived': 0,
          'owner_player_id': box.ownerPlayerId,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
        });
      }
      await _auditTxn(
        txn,
        sessionId: session.id,
        eventType: 'session_created',
        entityType: 'session',
        entityId: session.id,
      );
    });
    return session;
  }

  Future<void> addPlayer(String sessionId, String name) async {
    final snapshot = await load(sessionId);
    _ensureCanAddPlayer(snapshot.session);
    await _db.transaction((txn) async {
      await _attachPlayer(
        txn,
        sessionId,
        name,
        snapshot.players.length,
        DateTime.now().toUtc(),
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'player_added',
        entityType: 'player',
        details: name.trim(),
      );
    });
  }

  Future<void> addPlayerById(String sessionId, String playerId) async {
    final snapshot = await load(sessionId);
    _ensureCanAddPlayer(snapshot.session);
    if (snapshot.players.any((player) => player.playerId == playerId)) {
      throw const ValidationException(
        DomainErrorCode.duplicatePlayer,
        'Player is already in this session',
      );
    }
    await _db.transaction((txn) async {
      await _attachExistingPlayer(
        txn,
        sessionId,
        playerId,
        snapshot.players.length,
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'player_added',
        entityType: 'player',
        entityId: playerId,
      );
    });
  }

  Future<void> removePlayer(String sessionId, String playerId) async {
    final snapshot = await load(sessionId);
    _ensureDraft(snapshot.session);
    _requirePlayer(snapshot, playerId);
    final hasMoney = Accounting.effective(snapshot.ledger)
        .any((entry) => entry.playerId == playerId);
    if (hasMoney) {
      throw const ValidationException(
        DomainErrorCode.sessionLocked,
        'Cannot remove a player who already has ledger entries',
      );
    }
    await _db.transaction((txn) async {
      await txn.update(
        'expense_boxes',
        {
          'owner_player_id': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'session_id = ? AND owner_player_id = ?',
        whereArgs: [sessionId, playerId],
      );
      await txn.delete(
        'session_players',
        where: 'session_id = ? AND player_id = ?',
        whereArgs: [sessionId, playerId],
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'player_removed',
        entityType: 'player',
        entityId: playerId,
      );
    });
  }

  Future<void> addStage(
    String sessionId, {
    required GameType gameType,
    required StageLimitType limitType,
    int? limitValue,
  }) async {
    final snapshot = await load(sessionId);
    _ensureDraft(snapshot.session);
    _validateStage(limitType, limitValue);
    await _db.transaction((txn) async {
      await txn.insert('stages', {
        'id': _uuid.v4(),
        'session_id': sessionId,
        'game_type': gameType.storageValue,
        'limit_type': limitType.storageValue,
        'limit_value': limitType == StageLimitType.none ? null : limitValue,
        'sort_order': snapshot.stages.length,
        'completed': 0,
        'started_at': null,
      });
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'stage_added',
        entityType: 'stage',
        details: '${gameType.storageValue}:${limitType.storageValue}',
      );
    });
  }

  Future<void> updateStage(
    String sessionId,
    String stageId, {
    required GameType gameType,
    required StageLimitType limitType,
    int? limitValue,
  }) async {
    final snapshot = await load(sessionId);
    _ensureDraft(snapshot.session);
    _requireStage(snapshot, stageId);
    _validateStage(limitType, limitValue);
    await _db.transaction((txn) async {
      await txn.update(
        'stages',
        {
          'game_type': gameType.storageValue,
          'limit_type': limitType.storageValue,
          'limit_value': limitType == StageLimitType.none ? null : limitValue,
        },
        where: 'id = ? AND session_id = ?',
        whereArgs: [stageId, sessionId],
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'stage_edited',
        entityType: 'stage',
        entityId: stageId,
      );
    });
  }

  Future<void> removeStage(String sessionId, String stageId) async {
    final snapshot = await load(sessionId);
    _ensureDraft(snapshot.session);
    _requireStage(snapshot, stageId);
    await _db.transaction((txn) async {
      await txn.delete(
        'stages',
        where: 'id = ? AND session_id = ?',
        whereArgs: [stageId, sessionId],
      );
      final remaining = snapshot.stages
          .where((stage) => stage.id != stageId)
          .toList();
      for (var i = 0; i < remaining.length; i++) {
        await txn.update(
          'stages',
          {'sort_order': i},
          where: 'id = ?',
          whereArgs: [remaining[i].id],
        );
      }
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'stage_removed',
        entityType: 'stage',
        entityId: stageId,
      );
    });
  }

  Future<void> startStage(String sessionId, String stageId) async {
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.running) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Stages can be started only while the session is running',
      );
    }
    final stage = _requireStage(snapshot, stageId);
    if (stage.completed) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Completed stages cannot be started',
      );
    }
    final previous = snapshot.stages.where(
      (item) => item.sortOrder < stage.sortOrder,
    );
    if (previous.any((item) => !item.completed)) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Finish the previous stage first',
      );
    }
    final running = snapshot.stages.where(
      (item) => item.isStarted && !item.completed && item.id != stageId,
    );
    if (running.isNotEmpty) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Another stage is already running',
      );
    }
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction((txn) async {
      await txn.update(
        'stages',
        {'started_at': stage.startedAt?.toUtc().toIso8601String() ?? now},
        where: 'id = ? AND session_id = ?',
        whereArgs: [stageId, sessionId],
      );
      await txn.update(
        'sessions',
        {
          'current_stage_id': stageId,
          'updated_at': now,
          'revision': snapshot.session.revision + 1,
        },
        where: 'id = ?',
        whereArgs: [sessionId],
      );
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'stage_started',
        entityType: 'stage',
        entityId: stageId,
      );
    });
  }

  Future<void> addBox(
    String sessionId,
    String name,
    int target, {
    String? ownerPlayerId,
  }) async {
    final snapshot = await load(sessionId);
    _ensureDraft(snapshot.session);
    if (name.trim().isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Expense box name is required',
      );
    }
    if (target <= 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Expense target must be positive',
      );
    }
    if (ownerPlayerId != null) _requirePlayer(snapshot, ownerPlayerId);
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction((txn) async {
      await txn.insert('expense_boxes', {
        'id': _uuid.v4(),
        'session_id': sessionId,
        'name': name.trim(),
        'target_amount': target,
        'currency_code': snapshot.session.currency.code,
        'sort_order': snapshot.boxes.length,
        'archived': 0,
        'owner_player_id': ownerPlayerId,
        'created_at': now,
        'updated_at': now,
      });
      await _touch(txn, snapshot.session);
    });
  }

  Future<void> setBoxOwner({
    required String sessionId,
    required String boxId,
    required String? ownerPlayerId,
  }) async {
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    if (snapshot.boxes.every((box) => box.id != boxId)) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Box not found',
      );
    }
    if (ownerPlayerId != null) _requirePlayer(snapshot, ownerPlayerId);
    await _db.transaction((txn) async {
      await txn.update(
        'expense_boxes',
        {
          'owner_player_id': ownerPlayerId,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'id = ? AND session_id = ?',
        whereArgs: [boxId, sessionId],
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'box_owner_set',
        entityType: 'expense_box',
        entityId: boxId,
        details: ownerPlayerId,
      );
    });
  }

  Future<void> startSession(String sessionId) =>
      _transition(sessionId, SessionStatus.draft, SessionStatus.running);

  Future<void> markReview(String sessionId) =>
      _transition(sessionId, SessionStatus.running, SessionStatus.review);

  Future<void> archiveSession(String sessionId) =>
      _transition(sessionId, SessionStatus.settled, SessionStatus.archived);

  Future<void> reopenSession(String sessionId, String reason) async {
    _requireReason(reason);
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.settled) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Only a settled session can be reopened',
      );
    }
    await _setStatus(snapshot.session, SessionStatus.review, reason: reason);
  }

  Future<void> recordBuyIn({
    required String sessionId,
    required String playerId,
    required int amount,
    String? operationId,
    bool correction = false,
  }) async {
    final snapshot = await load(sessionId);
    _ensureRunningOrReviewBuyIn(snapshot.session, correction: correction);
    _requirePlayer(snapshot, playerId);
    final money = Money(amount, currency: snapshot.session.currency);
    BuyInValidator.validate(money, buyInUnit: snapshot.session.buyInUnit);
    final hasBuyIn = Accounting.effective(snapshot.ledger).any(
      (entry) =>
          entry.playerId == playerId &&
          entry.category == LedgerCategory.initialBuyIn,
    );
    await _appendLedger(
      snapshot: snapshot,
      category: hasBuyIn ? LedgerCategory.topUp : LedgerCategory.initialBuyIn,
      amount: money,
      playerId: playerId,
      operationId: operationId,
    );
  }

  Future<void> recordCashOut({
    required String sessionId,
    required String playerId,
    required int amount,
    String? operationId,
  }) async {
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    if (snapshot.session.status == SessionStatus.draft) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Cash-out is not available in draft',
      );
    }
    if (snapshot.session.status == SessionStatus.running &&
        !snapshot.session.allowPartialCashOut) {
      throw const ValidationException(
        DomainErrorCode.cashOutNotAllowed,
        'Partial cash-out is disabled for this session',
      );
    }
    _requirePlayer(snapshot, playerId);
    if (amount < 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Cash-out cannot be negative',
      );
    }
    await _appendLedger(
      snapshot: snapshot,
      category: LedgerCategory.cashOut,
      amount: Money(amount, currency: snapshot.session.currency),
      playerId: playerId,
      operationId: operationId,
    );
  }

  Future<void> collectExpense({
    required String sessionId,
    required String boxId,
    required int amount,
    bool overrideTarget = false,
    String? reason,
    String? note,
    String? operationId,
  }) async {
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.running &&
        snapshot.session.status != SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Collections are allowed while running or in review',
      );
    }
    if (amount <= 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Collection must be positive',
      );
    }
    final box = snapshot.boxFunding.where((item) => item.boxId == boxId);
    if (box.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Box not found',
      );
    }
    final funding = box.first;
    if (snapshot.session.stopWhenFunded &&
        funding.isFunded &&
        !overrideTarget) {
      throw const ValidationException(
        DomainErrorCode.collectionExceedsTarget,
        'Box is already funded',
      );
    }
    if (amount > funding.remaining.amount && !overrideTarget) {
      throw const ValidationException(
        DomainErrorCode.collectionExceedsTarget,
        'Collection exceeds remaining target',
      );
    }
    if (overrideTarget) _requireReason(reason);
    await _appendLedger(
      snapshot: snapshot,
      category: LedgerCategory.expenseCollection,
      amount: Money(amount, currency: snapshot.session.currency),
      boxId: boxId,
      note: note,
      reason: reason,
      operationId: operationId,
    );
  }

  Future<void> coverShortfall({
    required String sessionId,
    required String boxId,
    required int amount,
    required String reason,
    String? operationId,
  }) async {
    _requireReason(reason);
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Coverage is recorded during review',
      );
    }
    if (amount <= 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Coverage must be positive',
      );
    }
    await _appendLedger(
      snapshot: snapshot,
      category: LedgerCategory.expenseCoverage,
      amount: Money(amount, currency: snapshot.session.currency),
      boxId: boxId,
      reason: reason,
      operationId: operationId,
    );
  }

  Future<void> editBoxTarget({
    required String sessionId,
    required String boxId,
    required int target,
    required String reason,
  }) async {
    _requireReason(reason);
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    if (target <= 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Expense target must be positive',
      );
    }
    await _db.transaction((txn) async {
      await txn.update(
        'expense_boxes',
        {
          'target_amount': target,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'id = ? AND session_id = ?',
        whereArgs: [boxId, sessionId],
      );
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'box_target_edited',
        entityType: 'expense_box',
        entityId: boxId,
        reason: reason,
        details: '$target',
      );
    });
  }

  Future<void> allocateBox({
    required String sessionId,
    required String boxId,
    required Map<String, int> amountsByPlayer,
  }) async {
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Allocations are recorded during review',
      );
    }
    final funding = snapshot.boxFunding.firstWhere(
      (item) => item.boxId == boxId,
      orElse: () => throw const ValidationException(
        DomainErrorCode.notFound,
        'Box not found',
      ),
    );
    if (!funding.isFunded) {
      throw const ValidationException(
        DomainErrorCode.settlementBlocked,
        'Box must be fully funded before allocation',
      );
    }
    var total = 0;
    for (final entry in amountsByPlayer.entries) {
      _requirePlayer(snapshot, entry.key);
      if (entry.value < 0) {
        throw const ValidationException(
          DomainErrorCode.invalidSplit,
          'Allocation amounts cannot be negative',
        );
      }
      total += entry.value;
    }
    if (total != funding.target.amount) {
      throw const ValidationException(
        DomainErrorCode.allocationMismatch,
        'Allocations must equal the box target',
      );
    }
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction((txn) async {
      await txn.delete(
        'expense_allocations',
        where: 'session_id = ? AND box_id = ?',
        whereArgs: [sessionId, boxId],
      );
      for (final entry in amountsByPlayer.entries) {
        if (entry.value == 0) continue;
        await txn.insert('expense_allocations', {
          'id': _uuid.v4(),
          'session_id': sessionId,
          'box_id': boxId,
          'player_id': entry.key,
          'amount': entry.value,
          'created_at': now,
        });
      }
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'box_allocated',
        entityType: 'expense_box',
        entityId: boxId,
      );
    });
  }

  Future<void> reverseTransaction({
    required String sessionId,
    required String transactionId,
    required String reason,
  }) async {
    _requireReason(reason);
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    final original = snapshot.ledger.where(
      (entry) => entry.id == transactionId,
    );
    if (original.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Transaction not found',
      );
    }
    if (snapshot.ledger.any((entry) => entry.reversesId == transactionId)) {
      throw const ValidationException(
        DomainErrorCode.alreadyReversed,
        'Transaction already reversed',
      );
    }
    final entry = original.first;
    await _appendLedger(
      snapshot: snapshot,
      category: LedgerCategory.reversal,
      amount: entry.amount,
      playerId: entry.playerId,
      boxId: entry.boxId,
      reason: reason,
      reversesId: entry.id,
    );
  }

  /// Reverses [transactionId] and writes a replacement with [newAmount].
  Future<void> replaceLedgerAmount({
    required String sessionId,
    required String transactionId,
    required int newAmount,
    required String reason,
  }) async {
    _requireReason(reason);
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    final original = snapshot.ledger.where(
      (entry) => entry.id == transactionId,
    );
    if (original.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Transaction not found',
      );
    }
    if (snapshot.ledger.any((entry) => entry.reversesId == transactionId)) {
      throw const ValidationException(
        DomainErrorCode.alreadyReversed,
        'Transaction already reversed',
      );
    }
    final entry = original.first;
    if (entry.category == LedgerCategory.reversal) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'A reversal cannot be replaced',
      );
    }
    if (newAmount == entry.amount.amount) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Replacement amount must differ from the original',
      );
    }
    await reverseTransaction(
      sessionId: sessionId,
      transactionId: transactionId,
      reason: reason,
    );
    switch (entry.category) {
      case LedgerCategory.initialBuyIn:
      case LedgerCategory.topUp:
        if (entry.playerId == null) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Buy-in is missing a player',
          );
        }
        await recordBuyIn(
          sessionId: sessionId,
          playerId: entry.playerId!,
          amount: newAmount,
          correction: true,
        );
      case LedgerCategory.cashOut:
        if (entry.playerId == null) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Cash-out is missing a player',
          );
        }
        await recordCashOut(
          sessionId: sessionId,
          playerId: entry.playerId!,
          amount: newAmount,
        );
      case LedgerCategory.expenseCollection:
        if (entry.boxId == null) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Collection is missing a box',
          );
        }
        await collectExpense(
          sessionId: sessionId,
          boxId: entry.boxId!,
          amount: newAmount,
          reason: reason,
        );
      case LedgerCategory.expenseCoverage:
        if (entry.boxId == null) {
          throw const ValidationException(
            DomainErrorCode.notFound,
            'Coverage is missing a box',
          );
        }
        await coverShortfall(
          sessionId: sessionId,
          boxId: entry.boxId!,
          amount: newAmount,
          reason: reason,
        );
      case LedgerCategory.manualAdjustment:
      case LedgerCategory.reversal:
        throw const ValidationException(
          DomainErrorCode.invalidTransition,
          'This transaction cannot be replaced',
        );
    }
  }

  Future<void> settle(String sessionId) async {
    final snapshot = await load(sessionId);
    if (snapshot.session.status != SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Settlement requires review status',
      );
    }
    if (!snapshot.reconciliation.canSettle) {
      throw const ValidationException(
        DomainErrorCode.settlementBlocked,
        'Reconciliation is not balanced',
      );
    }
    final now = DateTime.now().toUtc();
    final version = snapshot.settlements.length + 1;
    final settlementId = _uuid.v4();
    final report = {
      'invested': snapshot.reconciliation.totalInvested.amount,
      'cashOut': snapshot.reconciliation.totalCashOut.amount,
      'collections': snapshot.reconciliation.totalCollections.amount,
      'coverage': snapshot.reconciliation.totalCoverage.amount,
      'allocations': snapshot.reconciliation.totalAllocations.amount,
      'playerNet': snapshot.reconciliation.totalPlayerNet.amount,
      'unexplained': snapshot.reconciliation.unexplainedDifference.amount,
    };
    await _db.transaction((txn) async {
      await txn.insert('settlements', {
        'id': settlementId,
        'session_id': sessionId,
        'version': version,
        'created_at': now.toIso8601String(),
        'report_json': jsonEncode(report),
      });
      for (final total in snapshot.playerTotals) {
        await txn.insert('settlement_lines', {
          'id': _uuid.v4(),
          'settlement_id': settlementId,
          'player_id': total.playerId,
          'invested': total.invested.amount,
          'cash_out': total.cashOut.amount,
          'expense_adjustment': total.expenseAdjustment.amount,
          'net': total.net.amount,
        });
      }
      await txn.update(
        'sessions',
        {
          'status': SessionStatus.settled.storageValue,
          'updated_at': now.toIso8601String(),
          'revision': snapshot.session.revision + 1,
        },
        where: 'id = ?',
        whereArgs: [sessionId],
      );
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: 'session_settled',
        entityType: 'settlement',
        entityId: settlementId,
      );
    });
  }

  Future<void> setStageCompleted(
    String sessionId,
    String stageId,
    bool completed,
  ) async {
    final snapshot = await load(sessionId);
    _ensureOpen(snapshot.session);
    if (snapshot.session.status != SessionStatus.running &&
        snapshot.session.status != SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Stage completion is recorded after the session starts',
      );
    }
    final stage = _requireStage(snapshot, stageId);
    if (completed &&
        !stage.isStarted &&
        snapshot.session.status == SessionStatus.running) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Start the stage before marking it complete',
      );
    }
    await _db.transaction((txn) async {
      await txn.update(
        'stages',
        {'completed': completed ? 1 : 0},
        where: 'id = ? AND session_id = ?',
        whereArgs: [stageId, sessionId],
      );
      await txn.update(
        'sessions',
        {
          'current_stage_id': completed ? null : stageId,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [sessionId],
      );
      await _auditTxn(
        txn,
        sessionId: sessionId,
        eventType: completed ? 'stage_completed' : 'stage_reopened',
        entityType: 'stage',
        entityId: stageId,
      );
    });
  }

  Future<List<AuditEvent>> history({
    String? sessionId,
    String? playerId,
    String? eventType,
  }) async {
    final rows = await _db.query('audit_events', orderBy: 'created_at DESC');
    return [
      for (final row in rows)
        if ((sessionId == null || row['session_id'] == sessionId) &&
            (eventType == null || row['event_type'] == eventType) &&
            (playerId == null ||
                (row['details'] as String?)?.contains(playerId) == true ||
                row['entity_id'] == playerId))
          _auditFromRow(row),
    ];
  }

  Future<void> _transition(
    String sessionId,
    SessionStatus from,
    SessionStatus to,
  ) async {
    final snapshot = await load(sessionId);
    if (snapshot.session.status != from) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Unexpected session status',
      );
    }
    if (to == SessionStatus.running && snapshot.players.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Add at least one player before starting',
      );
    }
    await _setStatus(snapshot.session, to);
  }

  Future<void> _setStatus(
    PokerSession session,
    SessionStatus status, {
    String? reason,
  }) async {
    await _db.transaction((txn) async {
      await txn.update(
        'sessions',
        {
          'status': status.storageValue,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'revision': session.revision + 1,
        },
        where: 'id = ?',
        whereArgs: [session.id],
      );
      await _auditTxn(
        txn,
        sessionId: session.id,
        eventType: 'status_${status.storageValue}',
        entityType: 'session',
        entityId: session.id,
        reason: reason,
      );
    });
  }

  Future<void> _appendLedger({
    required SessionSnapshot snapshot,
    required LedgerCategory category,
    required Money amount,
    String? playerId,
    String? boxId,
    String? note,
    String? reason,
    String? operationId,
    String? reversesId,
  }) async {
    final op = operationId ?? _uuid.v4();
    final existing = await _db.query(
      'ledger_transactions',
      where: 'operation_id = ?',
      whereArgs: [op],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw const ValidationException(
        DomainErrorCode.duplicateOperation,
        'Duplicate operation',
      );
    }
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction((txn) async {
      await txn.insert('ledger_transactions', {
        'id': id,
        'session_id': snapshot.session.id,
        'player_id': playerId,
        'box_id': boxId,
        'category': category.storageValue,
        'amount': amount.amount,
        'currency_code': amount.currency.code,
        'note': note,
        'reason': reason,
        'operation_id': op,
        'reverses_id': reversesId,
        'created_at': now,
      });
      await _touch(txn, snapshot.session);
      await _auditTxn(
        txn,
        sessionId: snapshot.session.id,
        eventType: category.storageValue,
        entityType: 'ledger',
        entityId: id,
        reason: reason,
        transactionId: id,
        details: '${amount.amount}',
      );
    });
  }

  Future<String> _attachPlayer(
    DatabaseExecutor txn,
    String sessionId,
    String name,
    int sortOrder,
    DateTime now,
  ) async {
    final trimmed = _requirePlayerName(name);
    final existing = await txn.query(
      'players',
      where: 'name = ? COLLATE NOCASE',
      whereArgs: [trimmed],
      limit: 1,
    );
    final playerId = existing.isEmpty
        ? _uuid.v4()
        : existing.first['id']! as String;
    if (existing.isEmpty) {
      await txn.insert('players', {
        'id': playerId,
        'name': trimmed,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
    }
    await _attachExistingPlayer(txn, sessionId, playerId, sortOrder);
    return playerId;
  }

  Future<void> _attachExistingPlayer(
    DatabaseExecutor txn,
    String sessionId,
    String playerId,
    int sortOrder,
  ) async {
    final rows = await txn.query(
      'players',
      where: 'id = ?',
      whereArgs: [playerId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Player not found',
      );
    }
    final already = await txn.query(
      'session_players',
      where: 'session_id = ? AND player_id = ?',
      whereArgs: [sessionId, playerId],
      limit: 1,
    );
    if (already.isNotEmpty) {
      throw const ValidationException(
        DomainErrorCode.duplicatePlayer,
        'Player is already in this session',
      );
    }
    await txn.insert('session_players', {
      'session_id': sessionId,
      'player_id': playerId,
      'sort_order': sortOrder,
    });
  }

  Future<void> _touch(DatabaseExecutor txn, PokerSession session) {
    return txn.update(
      'sessions',
      {
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        'revision': session.revision + 1,
      },
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<void> _auditTxn(
    DatabaseExecutor txn, {
    String? sessionId,
    required String eventType,
    String? entityType,
    String? entityId,
    String? details,
    String? reason,
    String? transactionId,
  }) {
    return txn.insert('audit_events', {
      'id': _uuid.v4(),
      'session_id': sessionId,
      'event_type': eventType,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'actor_label': actorLabel,
      'entity_type': entityType,
      'entity_id': entityId,
      'details': details,
      'reason': reason,
      'transaction_id': transactionId,
    });
  }

  void _ensureOpen(PokerSession session) {
    if (session.isLocked) {
      throw const ValidationException(
        DomainErrorCode.sessionLocked,
        'Settled or archived sessions are read-only',
      );
    }
  }

  void _ensureDraft(PokerSession session) {
    if (session.status != SessionStatus.draft) {
      throw const ValidationException(
        DomainErrorCode.sessionLocked,
        'Configuration is locked after start',
      );
    }
  }

  void _ensureCanAddPlayer(PokerSession session) {
    _ensureOpen(session);
    if (session.status == SessionStatus.review) {
      throw const ValidationException(
        DomainErrorCode.invalidTransition,
        'Players cannot be added during review',
      );
    }
  }

  String _requirePlayerName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Player name is required',
      );
    }
    return trimmed;
  }

  Future<void> _ensureUniquePlayerName(String name, {String? exceptId}) async {
    final rows = await _db.query(
      'players',
      where: exceptId == null
          ? 'name = ? COLLATE NOCASE'
          : 'name = ? COLLATE NOCASE AND id != ?',
      whereArgs: exceptId == null ? [name] : [name, exceptId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      throw const ValidationException(
        DomainErrorCode.duplicatePlayer,
        'A player with this name already exists',
      );
    }
  }

  void _validateStage(StageLimitType limitType, int? limitValue) {
    if (limitType == StageLimitType.none) return;
    if (limitValue == null || limitValue <= 0) {
      throw const ValidationException(
        DomainErrorCode.invalidStage,
        'Stage limit must be a positive number',
      );
    }
  }

  Stage _requireStage(SessionSnapshot snapshot, String stageId) {
    for (final stage in snapshot.stages) {
      if (stage.id == stageId) return stage;
    }
    throw const ValidationException(
      DomainErrorCode.notFound,
      'Stage not found',
    );
  }

  void _ensureRunningOrReviewBuyIn(
    PokerSession session, {
    bool correction = false,
  }) {
    if (session.status == SessionStatus.running) return;
    if (correction && session.status == SessionStatus.review) return;
    throw const ValidationException(
      DomainErrorCode.invalidTransition,
      'Buy-in and top-up are recorded while the session is running',
    );
  }

  void _requirePlayer(SessionSnapshot snapshot, String playerId) {
    if (!snapshot.players.any((player) => player.playerId == playerId)) {
      throw const ValidationException(
        DomainErrorCode.notFound,
        'Player is not in this session',
      );
    }
  }

  void _requireReason(String? reason) {
    if (reason == null || reason.trim().isEmpty) {
      throw const ValidationException(
        DomainErrorCode.reasonRequired,
        'A reason is required',
      );
    }
  }

  Future<List<SessionPlayer>> _sessionPlayers(String sessionId) async {
    final rows = await _db.rawQuery(
      '''
SELECT sp.session_id, sp.player_id, sp.sort_order, p.name
FROM session_players sp
JOIN players p ON p.id = sp.player_id
WHERE sp.session_id = ?
ORDER BY sp.sort_order ASC
''',
      [sessionId],
    );
    return [
      for (final row in rows)
        SessionPlayer(
          sessionId: row['session_id']! as String,
          playerId: row['player_id']! as String,
          name: row['name']! as String,
          sortOrder: row['sort_order']! as int,
        ),
    ];
  }

  Future<List<Stage>> _stages(String sessionId) async {
    final rows = await _db.query(
      'stages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'sort_order ASC',
    );
    return [
      for (final row in rows)
        Stage(
          id: row['id']! as String,
          sessionId: row['session_id']! as String,
          gameType: GameType.fromStorage(row['game_type']! as String),
          limitType: StageLimitType.fromStorage(row['limit_type']! as String),
          limitValue: row['limit_value'] as int?,
          sortOrder: row['sort_order']! as int,
          completed: (row['completed']! as int) == 1,
          startedAt: row['started_at'] == null
              ? null
              : parseStoredUtc(row['started_at']! as String),
        ),
    ];
  }

  Future<List<ExpenseBox>> _boxes(String sessionId, Currency currency) async {
    final rows = await _db.query(
      'expense_boxes',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'sort_order ASC',
    );
    return [
      for (final row in rows)
        ExpenseBox(
          id: row['id']! as String,
          sessionId: row['session_id']! as String,
          name: row['name']! as String,
          target: Money(row['target_amount']! as int, currency: currency),
          sortOrder: row['sort_order']! as int,
          archived: (row['archived']! as int) == 1,
          createdAt: parseStoredUtc(row['created_at']! as String),
          updatedAt: parseStoredUtc(row['updated_at']! as String),
          ownerPlayerId: row['owner_player_id'] as String?,
        ),
    ];
  }

  Future<List<LedgerEntry>> _ledger(String sessionId, Currency currency) async {
    final rows = await _db.query(
      'ledger_transactions',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'created_at ASC',
    );
    return [
      for (final row in rows)
        LedgerEntry(
          id: row['id']! as String,
          sessionId: row['session_id']! as String,
          playerId: row['player_id'] as String?,
          boxId: row['box_id'] as String?,
          category: LedgerCategory.fromStorage(row['category']! as String),
          amount: Money(row['amount']! as int, currency: currency),
          note: row['note'] as String?,
          reason: row['reason'] as String?,
          operationId: row['operation_id']! as String,
          reversesId: row['reverses_id'] as String?,
          createdAt: parseStoredUtc(row['created_at']! as String),
        ),
    ];
  }

  Future<List<ExpenseAllocation>> _allocations(
    String sessionId,
    Currency currency,
  ) async {
    final rows = await _db.query(
      'expense_allocations',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return [
      for (final row in rows)
        ExpenseAllocation(
          id: row['id']! as String,
          sessionId: row['session_id']! as String,
          boxId: row['box_id']! as String,
          playerId: row['player_id']! as String,
          amount: Money(row['amount']! as int, currency: currency),
          createdAt: parseStoredUtc(row['created_at']! as String),
        ),
    ];
  }

  Future<List<AuditEvent>> _audit(String sessionId) async {
    final rows = await _db.query(
      'audit_events',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'created_at DESC',
    );
    return [for (final row in rows) _auditFromRow(row)];
  }

  Future<List<SettlementRecord>> _settlements(String sessionId) async {
    final rows = await _db.query(
      'settlements',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'version ASC',
    );
    return [
      for (final row in rows)
        SettlementRecord(
          id: row['id']! as String,
          sessionId: row['session_id']! as String,
          version: row['version']! as int,
          createdAt: parseStoredUtc(row['created_at']! as String),
          reportJson: row['report_json']! as String,
        ),
    ];
  }

  AuditEvent _auditFromRow(Map<String, Object?> row) => AuditEvent(
    id: row['id']! as String,
    sessionId: row['session_id'] as String?,
    eventType: row['event_type']! as String,
    createdAt: parseStoredUtc(row['created_at']! as String),
    actorLabel: row['actor_label']! as String,
    entityType: row['entity_type'] as String?,
    entityId: row['entity_id'] as String?,
    details: row['details'] as String?,
    reason: row['reason'] as String?,
    transactionId: row['transaction_id'] as String?,
  );
}
