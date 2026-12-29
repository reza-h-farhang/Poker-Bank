/// A reusable local player profile.
final class Player {
  const Player({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// A player joined to one session.
final class SessionPlayer {
  const SessionPlayer({
    required this.sessionId,
    required this.playerId,
    required this.name,
    required this.sortOrder,
  });

  final String sessionId;
  final String playerId;
  final String name;
  final int sortOrder;
}
