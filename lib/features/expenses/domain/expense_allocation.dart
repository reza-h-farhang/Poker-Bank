import '../../../core/money/money.dart';

/// Assignment of a funded expense box to a session player.
final class ExpenseAllocation {
  const ExpenseAllocation({
    required this.id,
    required this.sessionId,
    required this.boxId,
    required this.playerId,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String sessionId;
  final String boxId;
  final String playerId;
  final Money amount;
  final DateTime createdAt;
}
