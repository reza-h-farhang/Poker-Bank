import '../domain/poker_session.dart';

/// Persistence boundary for sessions.
abstract interface class SessionRepository {
  Future<void> insert(PokerSession session);

  Future<PokerSession?> findById(String id);

  Future<List<PokerSession>> listAll();
}
