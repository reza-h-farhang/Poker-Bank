/// Append-only record of a banker action.
final class AuditEvent {
  const AuditEvent({
    required this.id,
    required this.eventType,
    required this.createdAt,
    required this.actorLabel,
    this.sessionId,
    this.entityType,
    this.entityId,
    this.details,
    this.reason,
    this.transactionId,
  });

  final String id;
  final String? sessionId;
  final String eventType;
  final DateTime createdAt;
  final String actorLabel;
  final String? entityType;
  final String? entityId;
  final String? details;
  final String? reason;
  final String? transactionId;
}
