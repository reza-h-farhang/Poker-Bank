import '../../../core/money/money.dart';

/// Named expense category with a target amount.
final class ExpenseBox {
  const ExpenseBox({
    required this.id,
    required this.sessionId,
    required this.name,
    required this.target,
    required this.sortOrder,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
    this.ownerPlayerId,
  });

  final String id;
  final String sessionId;
  final String name;
  final Money target;
  final int sortOrder;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Session player who owns this box. Allocation can still be split later.
  final String? ownerPlayerId;
}
