import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/notifications/stage_alarm.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../../players/presentation/player_picker.dart';
import '../../settlement/domain/accounting.dart';
import '../../stages/domain/stage.dart';
import '../../stages/presentation/stage_labels.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';
import 'expenses_view.dart';
import 'session_actions.dart';
import 'session_details_view.dart';
import 'session_player_setup.dart';

class ActiveSessionView extends ConsumerStatefulWidget {
  const ActiveSessionView({
    super.key,
    required this.snapshot,
    required this.code,
  });

  final SessionSnapshot snapshot;
  final String code;

  @override
  ConsumerState<ActiveSessionView> createState() => _ActiveSessionViewState();
}

class _ActiveSessionViewState extends ConsumerState<ActiveSessionView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  Timer? _timer;
  final _notified = <String>{};
  DateTime _now = DateTime.now().toUtc();

  SessionSnapshot get snapshot => widget.snapshot;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now().toUtc());
      _notifyIfNeeded();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rescheduleAlarms();
      _notifyIfNeeded();
    });
  }

  @override
  void didUpdateWidget(covariant ActiveSessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _notifyIfNeeded();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _rescheduleAlarms() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    for (final stage in snapshot.stages) {
      final endsAt = stage.endsAt;
      if (stage.completed || endsAt == null) continue;
      await StageAlarm.instance.schedule(
        stageId: stage.id,
        endsAtUtc: endsAt,
        title: l10n.stageTimeUp,
        body: l10n.stageAlarmBody,
      );
    }
  }

  Future<void> _notifyIfNeeded() async {
    for (final stage in snapshot.stages) {
      if (stage.completed || !stage.isTimeUpAt(_now)) continue;
      if (_notified.contains(stage.id)) continue;
      _notified.add(stage.id);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.stageTimeUp),
          content: Text(l10n.stageTimeUpBody),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stage = currentStageOf(snapshot);
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.openSession} ${widget.code}'),
        actions: [
          IconButton(
            tooltip: l10n.openMenu,
            icon: const Icon(Icons.more_horiz),
            onPressed: () => _menu(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (stage != null) _StageBanner(stage: stage, now: _now),
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: l10n.tabPlayers),
              Tab(text: l10n.tabExpenses),
              Tab(text: l10n.tabActivity),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _PlayersPane(snapshot: snapshot),
                ExpensesView(sessionId: snapshot.session.id, embedded: true),
                _ActivityPane(snapshot: snapshot),
              ],
            ),
          ),
          _ActionDock(snapshot: snapshot, onCollect: () => _tabs.animateTo(1)),
        ],
      ),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final next = nextStageOf(snapshot);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (snapshot.session.status != SessionStatus.review)
            ListTile(
              title: Text(l10n.addExistingPlayer),
              onTap: () => Navigator.pop(context, 'player'),
            ),
          if (next != null && !next.isStarted)
            ListTile(
              title: Text(l10n.startStage),
              onTap: () => Navigator.pop(context, 'startStage'),
            ),
          if (next != null && next.isStarted)
            ListTile(
              title: Text(l10n.markComplete),
              onTap: () => Navigator.pop(context, 'completeStage'),
            ),
          ListTile(
            title: Text(l10n.tabStages),
            onTap: () => Navigator.pop(context, 'stages'),
          ),
          ListTile(
            title: Text(l10n.calculator),
            onTap: () => Navigator.pop(context, 'calc'),
          ),
          if (snapshot.session.status == SessionStatus.running)
            ListTile(
              title: Text(l10n.finishGame),
              onTap: () => Navigator.pop(context, 'review'),
            ),
          if (snapshot.session.status == SessionStatus.review)
            ListTile(
              title: Text(l10n.settlement),
              onTap: () => Navigator.pop(context, 'settlement'),
            ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'player':
        await _addPlayer(context);
      case 'startStage':
        if (next != null) await _startStage(context, next);
      case 'completeStage':
        if (next != null) await _completeStage(context, next);
      case 'stages':
        await _showStages(context);
      case 'calc':
        await _showCalculator(context);
      case 'review':
        await runSessionAction(context, ref, () {
          return ref.read(bankServiceProvider).markReview(snapshot.session.id);
        });
      case 'settlement':
        break;
    }
  }

  Future<void> _addPlayer(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final profiles = await ref.read(bankServiceProvider).listPlayers();
    final inSession = {for (final player in snapshot.players) player.playerId};
    final available = [
      for (final player in profiles)
        if (!inSession.contains(player.id))
          SessionPlayerOption.fromPlayer(player),
    ];
    if (!context.mounted) return;
    if (available.isEmpty) {
      final name = await askPlayerName(context, title: l10n.newPlayer);
      if (name == null || name.trim().isEmpty || !context.mounted) return;
      await runSessionAction(context, ref, () async {
        final bank = ref.read(bankServiceProvider);
        final player = await bank.createPlayer(name);
        await bank.addPlayerById(snapshot.session.id, player.id);
      });
      return;
    }
    final picked = await pickPlayer(context, players: available);
    if (picked == null || !context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .addPlayerById(snapshot.session.id, picked);
    });
  }

  Future<void> _startStage(BuildContext context, Stage stage) async {
    final l10n = AppLocalizations.of(context);
    await runSessionAction(context, ref, () async {
      await ref
          .read(bankServiceProvider)
          .startStage(snapshot.session.id, stage.id);
      final started = DateTime.now().toUtc();
      if (stage.limitType == StageLimitType.duration &&
          stage.limitValue != null) {
        await StageAlarm.instance.schedule(
          stageId: stage.id,
          endsAtUtc: started.add(Duration(minutes: stage.limitValue!)),
          title: l10n.stageTimeUp,
          body: l10n.stageAlarmBody,
        );
      }
    });
  }

  Future<void> _completeStage(BuildContext context, Stage stage) async {
    await StageAlarm.instance.cancel(stage.id);
    if (!context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .setStageCompleted(snapshot.session.id, stage.id, true);
    });
  }

  Future<void> _showStages(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.tabStages, style: Theme.of(context).textTheme.titleMedium),
          for (final stage in snapshot.stages)
            ListTile(
              title: Text(gameTypeLabel(l10n, stage.gameType)),
              subtitle: Text(stageLimitLabel(l10n, stage)),
              trailing: stage.completed ? const Icon(Icons.check) : null,
            ),
        ],
      ),
    );
  }

  Future<void> _showCalculator(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: _FeeCalculator(snapshot: snapshot),
      ),
    );
  }
}

class _StageBanner extends StatelessWidget {
  const _StageBanner({required this.stage, required this.now});

  final Stage stage;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final started = stage.startedAt;
    final ends = stage.endsAt;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.accent.withValues(alpha: 0.18),
            child: Icon(
              gameIconFor(stage.gameType.storageValue),
              color: AppTheme.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gameTypeLabel(l10n, stage.gameType),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  [
                    if (started != null)
                      '${l10n.startedAt} ${localClockText(context, started)}',
                    if (ends != null)
                      l10n.endsAt(localClockText(context, ends)),
                    if (stage.limitType == StageLimitType.duration &&
                        stage.isStarted)
                      '${l10n.remainingTime}: ${formatCountdown(stage.remainingAt(now))}',
                    if (!stage.isStarted) l10n.stageNotStarted,
                  ].join(' · '),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          StatusPill(
            label: stageLimitLabel(l10n, stage),
            color: AppTheme.accent,
          ),
        ],
      ),
    );
  }
}

class _PlayersPane extends ConsumerWidget {
  const _PlayersPane({required this.snapshot});

  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: snapshot.playerTotals.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final total = snapshot.playerTotals[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: PlayerAvatar(name: total.name),
          title: Text(total.name),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                moneyNumber(context, total.invested),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.add,
                onPressed: snapshot.session.status == SessionStatus.running
                    ? () => recordPlayerBuyIn(
                        context,
                        ref,
                        snapshot,
                        total.playerId,
                      )
                    : null,
              ),
              const SizedBox(width: 6),
              _RoundIconButton(
                icon: Icons.remove,
                onPressed:
                    snapshot.session.status == SessionStatus.running ||
                        snapshot.session.status == SessionStatus.review
                    ? () => recordPlayerCashOut(
                        context,
                        ref,
                        snapshot,
                        total.playerId,
                      )
                    : null,
              ),
            ],
          ),
          onTap: () => showPlayerSetup(context, ref, snapshot, total.playerId),
        );
      },
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _ActivityPane extends ConsumerWidget {
  const _ActivityPane({required this.snapshot});

  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = buildTimeline(context, snapshot);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppListCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              for (var i = 0; i < events.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(events[i].time),
                  title: Text(events[i].label),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.reverse, style: Theme.of(context).textTheme.labelLarge),
        for (final entry in snapshot.ledger.reversed)
          ListTile(
            title: Text(entry.category.storageValue),
            subtitle: Text(localTimeText(context, entry.createdAt)),
            trailing: Text(moneyText(context, entry.amount)),
            onLongPress: snapshot.session.isLocked
                ? null
                : () async {
                    final reason = await askReason(context);
                    if (reason == null || !context.mounted) return;
                    await runSessionAction(context, ref, () {
                      return ref
                          .read(bankServiceProvider)
                          .reverseTransaction(
                            sessionId: snapshot.session.id,
                            transactionId: entry.id,
                            reason: reason,
                          );
                    });
                  },
          ),
      ],
    );
  }
}

class _ActionDock extends ConsumerWidget {
  const _ActionDock({required this.snapshot, required this.onCollect});

  final SessionSnapshot snapshot;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final running = snapshot.session.status == SessionStatus.running;
    final pot = snapshot.reconciliation.tableResidual;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: PrimaryActionButton(
                    label: l10n.topUp,
                    icon: Icons.arrow_upward,
                    onPressed: running
                        ? () => _pickThen(
                            context,
                            ref,
                            (playerId) => recordPlayerBuyIn(
                              context,
                              ref,
                              snapshot,
                              playerId,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryActionButton(
                    label: l10n.cashOut,
                    icon: Icons.arrow_downward,
                    color: AppTheme.winner,
                    onPressed:
                        running ||
                            snapshot.session.status == SessionStatus.review
                        ? () => _pickThen(
                            context,
                            ref,
                            (playerId) => recordPlayerCashOut(
                              context,
                              ref,
                              snapshot,
                              playerId,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            QuietButton(
              label: l10n.collectExpenses,
              icon: Icons.savings_outlined,
              onPressed: onCollect,
            ),
            const SizedBox(height: 10),
            AppListCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.totalPot),
                        Text(
                          moneyNumber(
                            context,
                            pot.isNegative ? const Money.zero() : pot,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l10n.houseCollected),
                      Text(
                        moneyNumber(
                          context,
                          snapshot.reconciliation.totalCollections,
                        ),
                        style: const TextStyle(
                          color: AppTheme.winner,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickThen(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(String playerId) action,
  ) async {
    final picked = await pickSessionPlayer(context, snapshot);
    if (picked == null || !context.mounted) return;
    await action(picked);
  }
}

class _FeeCalculator extends StatefulWidget {
  const _FeeCalculator({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  State<_FeeCalculator> createState() => _FeeCalculatorState();
}

class _FeeCalculatorState extends State<_FeeCalculator> {
  final _win = TextEditingController();
  int? _fee;

  @override
  void dispose() {
    _win.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.calculator, style: Theme.of(context).textTheme.titleMedium),
        TextField(
          controller: _win,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.referenceWin),
          onSubmitted: (_) {
            try {
              final win = int.parse(_win.text.replaceAll(',', ''));
              setState(() {
                _fee = Accounting.referenceFee(
                  winAmount: win,
                  percent: widget.snapshot.session.feePercent,
                  minFee: widget.snapshot.session.feeMin,
                  maxFee: widget.snapshot.session.feeMax,
                );
              });
            } catch (_) {}
          },
        ),
        if (_fee != null)
          Text('${l10n.referenceFee}: ${moneyText(context, Money(_fee!))}'),
      ],
    );
  }
}
