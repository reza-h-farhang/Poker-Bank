import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../domain/session_snapshot.dart';
import 'expenses_view.dart';
import 'session_actions.dart';
import 'session_player_setup.dart';

class SettlementView extends ConsumerWidget {
  const SettlementView({super.key, required this.snapshot});

  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final report = snapshot.reconciliation;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settlement),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: report.canSettle
                ? () => runSessionAction(context, ref, () {
                    return ref
                        .read(bankServiceProvider)
                        .settle(snapshot.session.id);
                  })
                : null,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SectionLabel(l10n.playerCashOuts),
          AppListCard(
            child: Column(
              children: [
                for (final total in snapshot.playerTotals)
                  ListTile(
                    leading: PlayerAvatar(name: total.name),
                    title: Text(total.name),
                    subtitle: Text(
                      '${l10n.cashOut}: ${moneyNumber(context, total.cashOut)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          signedMoneyNumber(context, total.net),
                          style: TextStyle(
                            color: resultColor(context, total.status),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () =>
                        showPlayerSetup(context, ref, snapshot, total.playerId),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionLabel(l10n.expenseAllocation),
          AppListCard(
            child: Column(
              children: [
                for (final box in snapshot.boxFunding)
                  ListTile(
                    leading: Icon(boxIconFor(box.name), color: AppTheme.accent),
                    title: Text(
                      '${box.name} (${moneyNumber(context, box.target)})',
                    ),
                    subtitle: Text(
                      allocationSummary(
                        l10n: l10n,
                        snapshot: snapshot,
                        boxId: box.boxId,
                        target: box.target.amount,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => allocateExpenseBox(
                      context,
                      ref,
                      snapshot,
                      box.boxId,
                      box.target.amount,
                    ),
                    onLongPress: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ExpensesView(sessionId: snapshot.session.id),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!report.unfundedAmount.isZero)
            AppListCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.shortfall}: ${moneyText(context, report.unfundedAmount)}',
                    style: const TextStyle(
                      color: AppTheme.loser,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ExpensesView(sessionId: snapshot.session.id),
                      ),
                    ),
                    child: Text(l10n.collectExpenses),
                  ),
                ],
              ),
            ),
          if (report.playersMissingCashOut.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.playersMissingCashOut,
                style: const TextStyle(color: AppTheme.loser),
              ),
            ),
          if (!report.tableResidual.isZero)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${l10n.tableResidual}: ${moneyText(context, report.tableResidual)}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          if (!report.unallocatedAmount.isZero)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${l10n.unallocated}: ${moneyText(context, report.unallocatedAmount)}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (report.canSettle ? AppTheme.winner : AppTheme.warning)
                  .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  report.canSettle ? Icons.check_circle : Icons.info_outline,
                  color: report.canSettle ? AppTheme.winner : AppTheme.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.canSettle
                            ? l10n.balancesBalanced
                            : l10n.settlementBlocked,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l10n.balancesTotal(
                          moneyText(
                            context,
                            report.unexplainedDifference.isZero
                                ? const Money.zero()
                                : report.unexplainedDifference,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryActionButton(
            label: l10n.finalizeSettlement,
            onPressed: report.canSettle
                ? () => runSessionAction(context, ref, () {
                    return ref
                        .read(bankServiceProvider)
                        .settle(snapshot.session.id);
                  })
                : null,
          ),
        ],
      ),
    );
  }
}
