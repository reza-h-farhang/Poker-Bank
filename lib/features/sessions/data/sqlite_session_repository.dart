import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../../core/utils/app_datetime.dart';
import '../domain/poker_session.dart';
import '../domain/session_status.dart';
import 'session_repository.dart';

/// SQLite implementation of [SessionRepository].
final class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository(this._db);

  final Database _db;

  @override
  Future<void> insert(PokerSession session) async {
    await _db.insert('sessions', sessionToRow(session));
  }

  @override
  Future<PokerSession?> findById(String id) async {
    final rows = await _db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return sessionFromRow(rows.single);
  }

  @override
  Future<List<PokerSession>> listAll() async {
    final rows = await _db.query('sessions', orderBy: 'created_at DESC');
    return rows.map(sessionFromRow).toList(growable: false);
  }
}

Map<String, Object?> sessionToRow(PokerSession session) => {
  'id': session.id,
  'title': session.title,
  'status': session.status.storageValue,
  'buy_in_unit': session.buyInUnit.amount,
  'currency_code': session.currency.code,
  'notes': session.notes,
  'allow_partial_cash_out': session.allowPartialCashOut ? 1 : 0,
  'fee_percent': session.feePercent,
  'fee_min': session.feeMin,
  'fee_max': session.feeMax,
  'stop_when_funded': session.stopWhenFunded ? 1 : 0,
  'current_stage_id': session.currentStageId,
  'created_at': session.createdAt.toUtc().toIso8601String(),
  'updated_at': session.updatedAt.toUtc().toIso8601String(),
  'revision': session.revision,
};

PokerSession sessionFromRow(Map<String, Object?> row) {
  final currency = Currency.fromCode(row['currency_code']! as String);
  return PokerSession(
    id: row['id']! as String,
    title: row['title'] as String?,
    status: SessionStatus.fromStorage(row['status']! as String),
    buyInUnit: Money(row['buy_in_unit']! as int, currency: currency),
    currency: currency,
    notes: row['notes'] as String?,
    allowPartialCashOut: (row['allow_partial_cash_out'] as int? ?? 1) == 1,
    feePercent: row['fee_percent'] as int? ?? 0,
    feeMin: row['fee_min'] as int? ?? 0,
    feeMax: row['fee_max'] as int? ?? 0,
    stopWhenFunded: (row['stop_when_funded'] as int? ?? 1) == 1,
    currentStageId: row['current_stage_id'] as String?,
    createdAt: parseStoredUtc(row['created_at']! as String),
    updatedAt: parseStoredUtc(row['updated_at']! as String),
    revision: row['revision']! as int,
  );
}
