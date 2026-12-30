enum GameType {
  holdem('holdem'),
  omaha('omaha');

  const GameType(this.storageValue);
  final String storageValue;

  static GameType fromStorage(String value) =>
      values.firstWhere((item) => item.storageValue == value);
}

enum StageLimitType {
  duration('duration'),
  hands('hands'),
  none('none');

  const StageLimitType(this.storageValue);
  final String storageValue;

  static StageLimitType fromStorage(String value) =>
      values.firstWhere((item) => item.storageValue == value);
}

/// Informational session stage. Completion is marked manually.
final class Stage {
  const Stage({
    required this.id,
    required this.sessionId,
    required this.gameType,
    required this.limitType,
    required this.sortOrder,
    required this.completed,
    this.limitValue,
    this.startedAt,
  });

  final String id;
  final String sessionId;
  final GameType gameType;
  final StageLimitType limitType;

  /// Minutes when [limitType] is duration; hand count when hands; otherwise null.
  final int? limitValue;
  final int sortOrder;
  final bool completed;
  final DateTime? startedAt;

  bool get isStarted => startedAt != null;

  DateTime? get endsAt {
    if (limitType != StageLimitType.duration ||
        startedAt == null ||
        limitValue == null) {
      return null;
    }
    return startedAt!.add(Duration(minutes: limitValue!));
  }

  Duration remainingAt(DateTime now) {
    final end = endsAt;
    if (end == null) return Duration.zero;
    final left = end.difference(now.toUtc());
    return left.isNegative ? Duration.zero : left;
  }

  bool isTimeUpAt(DateTime now) {
    final end = endsAt;
    return end != null && !now.toUtc().isBefore(end);
  }
}
