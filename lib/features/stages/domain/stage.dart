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
  });

  final String id;
  final String sessionId;
  final GameType gameType;
  final StageLimitType limitType;
  final int? limitValue;
  final int sortOrder;
  final bool completed;
}
