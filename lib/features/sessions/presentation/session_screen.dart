import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../shared/ui.dart';
import '../../settlement/domain/accounting.dart';
import '../../stages/domain/stage.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';

class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(sessionSnapshotProvider(sessionId));
    return snapshot.when(
      data: (data) => DefaultTabController(
        length: 5,
        child: Scaffold(
          appBar: AppBar(
            title: Text(data.session.title ?? l10n.openSession),
            bottom: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: l10n.tabOverview),
                Tab(text: l10n.tabPlayers),
                Tab(text: l10n.tabExpenses),
                Tab(text: l10n.tabStages),
                Tab(text: l10n.tabHistory),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _OverviewTab(snapshot: data),
              _PlayersTab(snapshot: data),
              _ExpensesTab(snapshot: data),
              _StagesTab(snapshot: data),
              _HistoryTab(snapshot: data),
            ],
          ),
        ),
      ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(body: Center(child: Text('$error'))),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report = snapshot.reconciliation;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(statusLabel(l10n, snapshot.session.status)),
        const SizedBox(height: 8),
        Text(
          '${l10n.buyInUnitLabel}: ${moneyText(context, snapshot.session.buyInUnit)}',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (snapshot.session.status == SessionStatus.draft)
              FilledButton(
                onPressed: () => _run(context, ref, () {
                  return ref
                      .read(bankServiceProvider)
                      .startSession(snapshot.session.id);
                }),
                child: Text(l10n.startSession),
              ),
            if (snapshot.session.status == SessionStatus.running)
              FilledButton(
                onPressed: () => _run(context, ref, () {
                  return ref
                      .read(bankServiceProvider)
                      .markReview(snapshot.session.id);
                }),
                child: Text(l10n.markReview),
              ),
            if (snapshot.session.status == SessionStatus.review)
              FilledButton(
                onPressed: report.canSettle
                    ? () => _run(context, ref, () {
                        return ref
                            .read(bankServiceProvider)
                            .settle(snapshot.session.id);
                      })
                    : null,
                child: Text(l10n.settleSession),
              ),
            if (snapshot.session.status == SessionStatus.settled) ...[
              FilledButton(
                onPressed: () => _run(context, ref, () {
                  return ref
                      .read(bankServiceProvider)
                      .archiveSession(snapshot.session.id);
                }),
                child: Text(l10n.archiveSession),
              ),
              OutlinedButton(
                onPressed: () async {
                  final reason = await _askReason(context);
                  if (reason == null) return;
                  if (!context.mounted) return;
                  await _run(context, ref, () {
                    return ref
                        .read(bankServiceProvider)
                        .reopenSession(snapshot.session.id, reason);
                  });
                },
                child: Text(l10n.reopenSession),
              ),
            ],
            OutlinedButton(
              onPressed: () => _export(context, ref, 'json'),
              child: Text(l10n.exportJson),
            ),
            OutlinedButton(
              onPressed: () => _export(context, ref, 'csv'),
              child: Text(l10n.exportCsv),
            ),
            OutlinedButton(
              onPressed: () => _export(context, ref, 'pdf'),
              child: Text(l10n.exportPdf),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          l10n.reconciliation,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text('${l10n.invested}: ${moneyText(context, report.totalInvested)}'),
        Text('${l10n.cashOut}: ${moneyText(context, report.totalCashOut)}'),
        Text(
          '${l10n.collected}: ${moneyText(context, report.totalCollections)}',
        ),
        Text(
          '${l10n.unexplained}: ${moneyText(context, report.unexplainedDifference)}',
        ),
        if (!report.canSettle &&
            snapshot.session.status == SessionStatus.review)
          Text(l10n.settlementBlocked),
        const SizedBox(height: 16),
        Text(l10n.calculator, style: Theme.of(context).textTheme.titleMedium),
        _FeeCalculator(snapshot: snapshot),
        if (snapshot.settlements.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('v${snapshot.settlements.last.version}'),
        ],
      ],
    );
  }
}

class _PlayersTab extends ConsumerWidget {
  const _PlayersTab({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!snapshot.session.isLocked)
          TextButton(
            onPressed: () async {
              final controller = TextEditingController();
              final name = await showDialog<String>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.addPlayer),
                  content: TextField(controller: controller),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(context, controller.text),
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              );
              controller.dispose();
              if (name == null) return;
              if (!context.mounted) return;
              await _run(context, ref, () {
                return ref
                    .read(bankServiceProvider)
                    .addPlayer(snapshot.session.id, name);
              });
            },
            child: Text(l10n.addPlayer),
          ),
        for (final total in snapshot.playerTotals)
          Card(
            child: ListTile(
              title: Text(total.name),
              subtitle: Text(
                '${l10n.invested}: ${moneyText(context, total.invested)} · ${resultLabel(l10n, total.status)}',
              ),
              trailing: Text(moneyText(context, total.net)),
              onTap: snapshot.session.isLocked
                  ? null
                  : () => _playerActions(context, ref, total.playerId),
            ),
          ),
      ],
    );
  }

  Future<void> _playerActions(
    BuildContext context,
    WidgetRef ref,
    String playerId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(l10n.buyIn),
            onTap: () => Navigator.pop(context, 'buyin'),
          ),
          ListTile(
            title: Text(l10n.cashOut),
            onTap: () => Navigator.pop(context, 'cashout'),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;
    final amount = await askAmount(
      context,
      title: action == 'buyin' ? l10n.buyIn : l10n.cashOut,
    );
    if (amount == null || !context.mounted) return;
    await _run(context, ref, () {
      final bank = ref.read(bankServiceProvider);
      if (action == 'buyin') {
        return bank.recordBuyIn(
          sessionId: snapshot.session.id,
          playerId: playerId,
          amount: amount,
        );
      }
      return bank.recordCashOut(
        sessionId: snapshot.session.id,
        playerId: playerId,
        amount: amount,
      );
    });
  }
}

class _ExpensesTab extends ConsumerWidget {
  const _ExpensesTab({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (snapshot.session.status == SessionStatus.draft)
          TextButton(
            onPressed: () async {
              final name = TextEditingController();
              final target = TextEditingController();
              final saved = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.addBox),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: name,
                        decoration: InputDecoration(labelText: l10n.boxName),
                      ),
                      TextField(
                        controller: target,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              );
              if (saved != true) return;
              if (!context.mounted) return;
              await _run(context, ref, () {
                return ref
                    .read(bankServiceProvider)
                    .addBox(
                      snapshot.session.id,
                      name.text,
                      int.parse(target.text),
                    );
              });
            },
            child: Text(l10n.addBox),
          ),
        for (final box in snapshot.boxFunding)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    box.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${l10n.target}: ${moneyText(context, box.target)}'),
                  Text(
                    '${l10n.collected}: ${moneyText(context, box.collected)}',
                  ),
                  Text(
                    '${l10n.remaining}: ${moneyText(context, box.remaining)}',
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (snapshot.session.status == SessionStatus.running ||
                          snapshot.session.status == SessionStatus.review)
                        TextButton(
                          onPressed: () async {
                            final amount = await askAmount(
                              context,
                              title: l10n.collectExpense,
                            );
                            if (amount == null || !context.mounted) return;
                            await _run(context, ref, () {
                              return ref
                                  .read(bankServiceProvider)
                                  .collectExpense(
                                    sessionId: snapshot.session.id,
                                    boxId: box.boxId,
                                    amount: amount,
                                  );
                            });
                          },
                          child: Text(l10n.collectExpense),
                        ),
                      if (snapshot.session.status == SessionStatus.review)
                        TextButton(
                          onPressed: () async {
                            final input = await askAmountWithReason(
                              context,
                              title: l10n.coverShortfall,
                            );
                            if (input == null || !context.mounted) return;
                            await _run(context, ref, () {
                              return ref
                                  .read(bankServiceProvider)
                                  .coverShortfall(
                                    sessionId: snapshot.session.id,
                                    boxId: box.boxId,
                                    amount: input.amount,
                                    reason: input.reason,
                                  );
                            });
                          },
                          child: Text(l10n.coverShortfall),
                        ),
                      if (snapshot.session.status == SessionStatus.review)
                        TextButton(
                          onPressed: () => _allocate(
                            context,
                            ref,
                            box.boxId,
                            box.target.amount,
                          ),
                          child: Text(l10n.allocateBox),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _allocate(
    BuildContext context,
    WidgetRef ref,
    String boxId,
    int target,
  ) async {
    if (snapshot.players.isEmpty) return;
    final controllers = {
      for (final player in snapshot.players)
        player.playerId: TextEditingController(
          text: player.playerId == snapshot.players.first.playerId
              ? '$target'
              : '0',
        ),
    };
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).allocateBox),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final player in snapshot.players)
              TextField(
                controller: controllers[player.playerId],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: player.name),
              ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
    );
    if (saved != true) {
      for (final controller in controllers.values) {
        controller.dispose();
      }
      return;
    }
    final amounts = {
      for (final player in snapshot.players)
        player.playerId: int.parse(controllers[player.playerId]!.text),
    };
    for (final controller in controllers.values) {
      controller.dispose();
    }
    if (!context.mounted) return;
    await _run(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .allocateBox(
            sessionId: snapshot.session.id,
            boxId: boxId,
            amountsByPlayer: amounts,
          );
    });
  }
}

class _StagesTab extends ConsumerWidget {
  const _StagesTab({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        if (snapshot.session.status == SessionStatus.draft)
          TextButton(
            onPressed: () => _run(context, ref, () {
              return ref
                  .read(bankServiceProvider)
                  .addStage(
                    snapshot.session.id,
                    gameType: GameType.omaha,
                    limitType: StageLimitType.hands,
                    limitValue: 20,
                  );
            }),
            child: Text(l10n.addStage),
          ),
        for (final stage in snapshot.stages)
          ListTile(
            title: Text(
              stage.gameType == GameType.holdem ? l10n.holdem : l10n.omaha,
            ),
            subtitle: Text(
              stage.limitType == StageLimitType.none
                  ? l10n.noLimit
                  : '${stage.limitValue ?? ''} ${stage.limitType == StageLimitType.hands ? l10n.hands : l10n.duration}',
            ),
            trailing: stage.completed
                ? const Icon(Icons.check)
                : TextButton(
                    onPressed: () => _run(context, ref, () {
                      return ref
                          .read(bankServiceProvider)
                          .setStageCompleted(
                            snapshot.session.id,
                            stage.id,
                            true,
                          );
                    }),
                    child: Text(l10n.markComplete),
                  ),
          ),
      ],
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab({required this.snapshot});
  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        for (final entry in snapshot.ledger.reversed)
          ListTile(
            title: Text(entry.category.storageValue),
            subtitle: Text(entry.createdAt.toLocal().toIso8601String()),
            trailing: Text(moneyText(context, entry.amount)),
            onLongPress:
                snapshot.session.isLocked ||
                    entry.category == LedgerCategory.reversal
                ? null
                : () async {
                    final reason = await _askReason(context);
                    if (reason == null || !context.mounted) return;
                    await _run(context, ref, () {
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
        for (final event in snapshot.audit)
          ListTile(
            dense: true,
            title: Text(event.eventType),
            subtitle: Text(event.reason ?? event.details ?? ''),
          ),
        Padding(padding: const EdgeInsets.all(16), child: Text(l10n.reverse)),
      ],
    );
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _win,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.referenceWin),
          onSubmitted: (_) {
            final win = int.tryParse(_win.text.replaceAll(',', '')) ?? 0;
            setState(() {
              _fee = Accounting.referenceFee(
                winAmount: win,
                percent: widget.snapshot.session.feePercent,
                minFee: widget.snapshot.session.feeMin,
                maxFee: widget.snapshot.session.feeMax,
              );
            });
          },
        ),
        if (_fee != null)
          Text('${l10n.referenceFee}: ${moneyText(context, Money(_fee!))}'),
      ],
    );
  }
}

Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action,
) async {
  final sessionId = context
      .findAncestorWidgetOfExactType<SessionScreen>()
      ?.sessionId;
  try {
    await action();
    invalidateBank(ref, sessionId);
  } catch (error) {
    if (context.mounted) showError(context, error);
  }
}

Future<String?> _askReason(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController();
  final reason = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.reasonLabel),
      content: TextField(controller: controller),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  controller.dispose();
  return (reason == null || reason.isEmpty) ? null : reason;
}

Future<void> _export(BuildContext context, WidgetRef ref, String kind) async {
  try {
    final sessionId = context
        .findAncestorWidgetOfExactType<SessionScreen>()!
        .sessionId;
    final snapshot = await ref.read(bankServiceProvider).load(sessionId);
    final dir = await getApplicationDocumentsDirectory();
    final export = ref.read(exportServiceProvider);
    final file = switch (kind) {
      'csv' => await export.writeCsv(dir, snapshot),
      'pdf' => await export.writePdf(dir, snapshot),
      _ => await export.writeJson(dir, snapshot),
    };
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  } catch (error) {
    if (context.mounted) showError(context, error);
  }
}
