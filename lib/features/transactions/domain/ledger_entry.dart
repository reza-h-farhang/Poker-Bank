import '../../../core/money/money.dart';

enum LedgerCategory {
  initialBuyIn('initial_buy_in'),
  topUp('top_up'),
  cashOut('cash_out'),
  expenseCollection('expense_collection'),
  expenseCoverage('expense_coverage'),
  reversal('reversal'),
  manualAdjustment('manual_adjustment');

  const LedgerCategory(this.storageValue);
  final String storageValue;

  static LedgerCategory fromStorage(String value) =>
      values.firstWhere((item) => item.storageValue == value);
}

/// Append-only financial transaction.
final class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.sessionId,
    required this.category,
    required this.amount,
    required this.operationId,
    required this.createdAt,
    this.playerId,
    this.boxId,
    this.note,
    this.reason,
    this.reversesId,
  });

  final String id;
  final String sessionId;
  final String? playerId;
  final String? boxId;
  final LedgerCategory category;
  final Money amount;
  final String? note;
  final String? reason;
  final String operationId;
  final String? reversesId;
  final DateTime createdAt;
}
