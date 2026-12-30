import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audit/audit_event.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';
import 'session_actions.dart';

class SessionDetailsView extends ConsumerWidget {
  const SessionDetailsView({
    super.key,
    required this.snapshot,
    required this.code,
    this.onMenu,
  });

  final SessionSnapshot snapshot;
  final String code;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final started = sessionStartedAt(snapshot);
    final ended = sessionEndedAt(snapshot);
    final events = buildTimeline(context, snapshot);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sessionDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => exportSession(context, ref, 'pdf'),
          ),
          if (onMenu != null)
            IconButton(icon: const Icon(Icons.more_horiz), onPressed: onMenu),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  snapshot.session.title ?? code,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              StatusPill(
                label: statusLabel(l10n, snapshot.session.status),
                color: snapshot.session.status == SessionStatus.settled
                    ? AppTheme.winner
                    : scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sessionGameSummary(l10n, snapshot.stages),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          Text(
            ended == null
                ? '${localDateText(context, started)} • ${localClockText(context, started)}'
                : '${localDateText(context, started)} • ${localClockText(context, started)} – ${localClockText(context, ended)}',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          AppListCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Row(
              children: [
                _Stat(
                  label: l10n.totalBuyIns,
                  value: moneyNumber(
                    context,
                    snapshot.reconciliation.totalInvested,
                  ),
                ),
                _Stat(
                  label: l10n.expenses,
                  value: moneyNumber(
                    context,
                    snapshot.reconciliation.totalCollections +
                        snapshot.reconciliation.totalCoverage,
                  ),
                ),
                _Stat(
                  label: l10n.netResult,
                  value: moneyNumber(
                    context,
                    snapshot.reconciliation.unexplainedDifference,
                  ),
                  color: snapshot.reconciliation.unexplainedDifference.isZero
                      ? AppTheme.winner
                      : AppTheme.loser,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel(l10n.activityTimeline),
          AppListCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                for (var i = 0; i < events.length; i++)
                  _TimelineRow(
                    time: events[i].time,
                    label: events[i].label,
                    last: i == events.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          QuietButton(
            label: l10n.exportReport,
            icon: Icons.download,
            onPressed: () => exportSession(context, ref, 'pdf'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class TimelineEvent {
  const TimelineEvent({
    required this.at,
    required this.time,
    required this.label,
  });

  final DateTime at;
  final String time;
  final String label;
}

List<TimelineEvent> buildTimeline(
  BuildContext context,
  SessionSnapshot snapshot,
) {
  final l10n = AppLocalizations.of(context);
  final events = <TimelineEvent>[];
  for (final event in snapshot.audit) {
    final label = _auditLabel(l10n, event);
    if (label == null) continue;
    events.add(
      TimelineEvent(
        at: event.createdAt,
        time: localClockText(context, event.createdAt),
        label: label,
      ),
    );
  }
  for (final entry in snapshot.ledger) {
    if (entry.category == LedgerCategory.reversal) continue;
    final label = _ledgerLabel(context, snapshot, entry);
    if (label == null) continue;
    events.add(
      TimelineEvent(
        at: entry.createdAt,
        time: localClockText(context, entry.createdAt),
        label: label,
      ),
    );
  }
  events.sort((a, b) => a.at.compareTo(b.at));
  return events;
}

String? _auditLabel(AppLocalizations l10n, AuditEvent event) {
  return switch (event.eventType) {
    'session_created' => l10n.sessionCreatedEvent,
    'status_running' => l10n.sessionStarted,
    'session_settled' || 'status_settled' => l10n.sessionSettledEvent,
    _ => null,
  };
}

String? _ledgerLabel(
  BuildContext context,
  SessionSnapshot snapshot,
  LedgerEntry entry,
) {
  final l10n = AppLocalizations.of(context);
  final amount = moneyNumber(context, entry.amount);
  final name = _playerName(snapshot, entry.playerId);
  return switch (entry.category) {
    LedgerCategory.initialBuyIn => l10n.playerJoined(name, amount),
    LedgerCategory.topUp => l10n.playerToppedUp(name, amount),
    LedgerCategory.cashOut => l10n.playerCashedOut(name, amount),
    LedgerCategory.expenseCollection => l10n.collectedExpensesEvent(amount),
    LedgerCategory.expenseCoverage => l10n.coverageEvent(amount),
    LedgerCategory.manualAdjustment => '${l10n.correctAmount} $amount',
    LedgerCategory.reversal => null,
  };
}

String _playerName(SessionSnapshot snapshot, String? playerId) {
  if (playerId == null) return '';
  for (final player in snapshot.players) {
    if (player.playerId == playerId) return player.name;
  }
  return playerId;
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.time,
    required this.label,
    required this.last,
  });

  final String time;
  final String label;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 22,
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
              ),
              if (!last)
                Container(
                  width: 2,
                  height: 28,
                  color: AppTheme.accent.withValues(alpha: 0.35),
                ),
            ],
          ),
        ),
        SizedBox(
          width: 72,
          child: Text(
            time,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Text(label)),
      ],
    );
  }
}
