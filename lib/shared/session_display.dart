import '../core/localization/generated/app_localizations.dart';
import '../core/utils/app_datetime.dart';
import '../features/sessions/domain/poker_session.dart';
import '../features/sessions/domain/session_snapshot.dart';
import '../features/stages/domain/stage.dart';
import '../features/stages/presentation/stage_labels.dart';

String sessionDisplayCode(
  PokerSession session,
  Iterable<PokerSession> sessions,
) {
  final day = formatLocalDayKey(session.createdAt);
  final sameDay = [
    for (final item in sessions)
      if (formatLocalDayKey(item.createdAt) == day) item,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final index = sameDay.indexWhere((item) => item.id == session.id) + 1;
  final sequence = (index <= 0 ? 1 : index).toString().padLeft(2, '0');
  return '#$day-$sequence';
}

String sessionTitleOrCode(
  PokerSession session,
  Iterable<PokerSession> sessions,
) {
  final title = session.title?.trim();
  if (title != null && title.isNotEmpty) return title;
  return sessionDisplayCode(session, sessions);
}

DateTime sessionStartedAt(SessionSnapshot snapshot) {
  for (final event in snapshot.audit) {
    if (event.eventType == 'session_started' ||
        event.eventType == 'status_running') {
      return event.createdAt;
    }
  }
  for (final stage in snapshot.stages) {
    if (stage.startedAt != null) return stage.startedAt!;
  }
  return snapshot.session.createdAt;
}

DateTime? sessionEndedAt(SessionSnapshot snapshot) {
  for (final event in snapshot.audit.reversed) {
    if (event.eventType == 'session_settled' ||
        event.eventType == 'status_settled') {
      return event.createdAt;
    }
  }
  if (snapshot.session.isLocked) return snapshot.session.updatedAt;
  return null;
}

Stage? currentStageOf(SessionSnapshot snapshot) {
  final started = snapshot.stages.where(
    (stage) => stage.isStarted && !stage.completed,
  );
  if (started.isNotEmpty) return started.first;
  return nextStageOf(snapshot);
}

Stage? nextStageOf(SessionSnapshot snapshot) {
  for (final stage in snapshot.stages) {
    if (!stage.completed) return stage;
  }
  return null;
}

String sessionGameSummary(AppLocalizations l10n, List<Stage> stages) {
  if (stages.isEmpty) return l10n.noStages;
  return stages.map((stage) => gameTypeLabel(l10n, stage.gameType)).join(' • ');
}

int fundingPercent(int funded, int target) {
  if (target <= 0) return 0;
  return (funded * 100) ~/ target;
}

String allocationSummary({
  required AppLocalizations l10n,
  required SessionSnapshot snapshot,
  required String boxId,
  required int target,
}) {
  final rows = [
    for (final allocation in snapshot.allocations)
      if (allocation.boxId == boxId && allocation.amount.isPositive) allocation,
  ];
  if (rows.isEmpty) return l10n.unassigned;
  final parts = <String>[];
  var exactPercents = true;
  for (final row in rows) {
    if (target <= 0 || (row.amount.amount * 100) % target != 0) {
      exactPercents = false;
      break;
    }
  }
  for (final row in rows) {
    final name = _playerName(snapshot, row.playerId);
    if (exactPercents && target > 0) {
      parts.add('$name ${(row.amount.amount * 100) ~/ target}%');
    } else {
      parts.add('$name ${row.amount.amount}');
    }
  }
  return parts.join(' + ');
}

String _playerName(SessionSnapshot snapshot, String playerId) {
  for (final player in snapshot.players) {
    if (player.playerId == playerId) return player.name;
  }
  return playerId;
}
