import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_datetime.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../../sessions/domain/session_snapshot.dart';
import '../../sessions/domain/session_status.dart';
import '../../sessions/presentation/create_session_screen.dart';
import '../../sessions/presentation/session_screen.dart';
import '../../stages/presentation/stage_labels.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onSeeAll, this.onOpenSettings});

  final VoidCallback? onSeeAll;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshots = ref.watch(sessionSnapshotsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: onOpenSettings,
        ),
        title: Text(
          l10n.appTitle,
          style: const TextStyle(
            color: AppTheme.accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: onOpenSettings,
          ),
        ],
      ),
      body: snapshots.when(
        data: (items) => _HomeBody(snapshots: items, onSeeAll: onSeeAll),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.snapshots, this.onSeeAll});

  final List<SessionSnapshot> snapshots;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final sessions = [for (final item in snapshots) item.session];
    final active = snapshots.where(
      (item) =>
          item.session.status == SessionStatus.running ||
          item.session.status == SessionStatus.review ||
          item.session.status == SessionStatus.draft,
    );
    final recent = snapshots
        .where(
          (item) =>
              item.session.status == SessionStatus.settled ||
              item.session.status == SessionStatus.archived,
        )
        .take(6)
        .toList();
    final activeSession = active.isEmpty ? null : active.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          l10n.hello,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.helloSubtitle,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        if (activeSession != null)
          _ActiveSessionCard(
            snapshot: activeSession,
            code: sessionDisplayCode(activeSession.session, sessions),
          )
        else
          AppListCard(
            padding: const EdgeInsets.all(20),
            child: Text(l10n.noActiveSession),
          ),
        const SizedBox(height: 14),
        PrimaryActionButton(
          label: l10n.newSession,
          icon: Icons.add,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CreateSessionScreen(),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.recentSessions,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(onPressed: onSeeAll, child: Text(l10n.seeAll)),
          ],
        ),
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.sessionsEmpty,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
        for (final snapshot in recent) ...[
          const SizedBox(height: 8),
          SessionSummaryTile(
            snapshot: snapshot,
            code: sessionDisplayCode(snapshot.session, sessions),
          ),
        ],
      ],
    );
  }
}

class _ActiveSessionCard extends StatelessWidget {
  const _ActiveSessionCard({required this.snapshot, required this.code});

  final SessionSnapshot snapshot;
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stage = currentStageOf(snapshot);
    final started = sessionStartedAt(snapshot);
    final pot = snapshot.reconciliation.tableResidual;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.accent.withValues(alpha: 0.92),
            const Color(0xFF1B3F9A),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.winner,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  snapshot.session.status == SessionStatus.draft
                      ? l10n.statusDraft
                      : l10n.activeSession,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(code, style: const TextStyle(color: Colors.white70)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage == null
                          ? (snapshot.session.title ?? l10n.openSession)
                          : gameTypeLabel(l10n, stage.gameType),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.startedAt} • ${localClockText(context, started)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    moneyNumber(
                      context,
                      pot.isNegative ? const Money.zero() : pot,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.totalPot,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          QuietButton(
            label: l10n.viewSession,
            icon: Icons.pause,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SessionScreen(sessionId: snapshot.session.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SessionSummaryTile extends StatelessWidget {
  const SessionSummaryTile({
    super.key,
    required this.snapshot,
    required this.code,
  });

  final SessionSnapshot snapshot;
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final started = sessionStartedAt(snapshot);
    final ended = sessionEndedAt(snapshot) ?? snapshot.session.updatedAt;
    final elapsed = formatElapsed(ended.difference(started));
    final games = sessionGameSummary(l10n, snapshot.stages);
    final settled =
        snapshot.session.status == SessionStatus.settled ||
        snapshot.session.status == SessionStatus.archived;
    return AppListCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SessionScreen(sessionId: snapshot.session.id),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: settled
                ? AppTheme.winner.withValues(alpha: 0.18)
                : AppTheme.accent.withValues(alpha: 0.18),
            child: Icon(
              settled ? Icons.check : Icons.schedule,
              color: settled ? AppTheme.winner : AppTheme.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snapshot.session.title ?? code,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$games • $elapsed',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                moneyNumber(context, snapshot.reconciliation.totalInvested),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                statusLabel(l10n, snapshot.session.status),
                style: TextStyle(
                  color: settled ? AppTheme.winner : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
