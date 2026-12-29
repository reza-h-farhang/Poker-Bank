import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import 'session_status.dart';

/// A poker gathering stored locally.
final class PokerSession {
  const PokerSession({
    required this.id,
    required this.status,
    required this.buyInUnit,
    required this.currency,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
    this.title,
    this.notes,
    this.allowPartialCashOut = true,
    this.feePercent = 0,
    this.feeMin = 0,
    this.feeMax = 0,
    this.stopWhenFunded = true,
    this.currentStageId,
  });

  final String id;
  final String? title;
  final SessionStatus status;
  final Money buyInUnit;
  final Currency currency;
  final String? notes;
  final bool allowPartialCashOut;
  final int feePercent;
  final int feeMin;
  final int feeMax;
  final bool stopWhenFunded;
  final String? currentStageId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int revision;

  bool get isEditableConfig => status == SessionStatus.draft;
  bool get isLocked =>
      status == SessionStatus.settled || status == SessionStatus.archived;

  PokerSession copyWith({
    String? title,
    SessionStatus? status,
    Money? buyInUnit,
    String? notes,
    bool? allowPartialCashOut,
    int? feePercent,
    int? feeMin,
    int? feeMax,
    bool? stopWhenFunded,
    String? currentStageId,
    DateTime? updatedAt,
    int? revision,
  }) {
    return PokerSession(
      id: id,
      title: title ?? this.title,
      status: status ?? this.status,
      buyInUnit: buyInUnit ?? this.buyInUnit,
      currency: currency,
      notes: notes ?? this.notes,
      allowPartialCashOut: allowPartialCashOut ?? this.allowPartialCashOut,
      feePercent: feePercent ?? this.feePercent,
      feeMin: feeMin ?? this.feeMin,
      feeMax: feeMax ?? this.feeMax,
      stopWhenFunded: stopWhenFunded ?? this.stopWhenFunded,
      currentStageId: currentStageId ?? this.currentStageId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
    );
  }
}
