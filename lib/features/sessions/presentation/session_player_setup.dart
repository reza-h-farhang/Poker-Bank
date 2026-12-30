import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/ui.dart';
import '../../settlement/domain/accounting.dart';
import '../../transactions/domain/ledger_entry.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';

Future<void> showPlayerSetup(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String playerId,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        PlayerSetupSheet(sessionId: snapshot.session.id, playerId: playerId),
  );
}

class PlayerSetupSheet extends ConsumerWidget {
  const PlayerSetupSheet({
    super.key,
    required this.sessionId,
    required this.playerId,
  });

  final String sessionId;
  final String playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(sessionSnapshotProvider(sessionId));
    return snapshot.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) =>
          Padding(padding: const EdgeInsets.all(24), child: Text('$error')),
      data: (data) {
        final player = data.players.firstWhere(
          (item) => item.playerId == playerId,
        );
        final live = Accounting.effective(data.ledger)
            .where((entry) => entry.playerId == playerId)
            .toList();
        final unit = data.session.buyInUnit.amount;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(l10n.playerSetup),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (data.session.status == SessionStatus.running)
                      FilledButton(
                        onPressed: () => _recordBuyIn(context, ref, data, unit),
                        child: Text(l10n.addTopUp),
                      ),
                    if (data.session.status == SessionStatus.running ||
                        data.session.status == SessionStatus.review)
                      OutlinedButton(
                        onPressed: () =>
                            _recordCashOut(context, ref, data, unit),
                        child: Text(l10n.cashOut),
                      ),
                    if (data.session.status == SessionStatus.draft)
                      TextButton(
                        onPressed: () => _remove(context, ref),
                        child: Text(l10n.removeFromSession),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.transactions,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (live.isEmpty) const Text('—'),
                for (final entry in live)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.category.storageValue),
                    subtitle: Text(localTimeText(context, entry.createdAt)),
                    trailing: Text(moneyText(context, entry.amount)),
                    onTap: data.session.isLocked
                        ? null
                        : () => _correct(context, ref, data, entry, unit),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _recordBuyIn(
    BuildContext context,
    WidgetRef ref,
    SessionSnapshot snapshot,
    int unit,
  ) async {
    final l10n = AppLocalizations.of(context);
    final amount = await askAmount(
      context,
      title: l10n.addTopUp,
      buyInUnit: unit,
    );
    if (amount == null || !context.mounted) return;
    await _run(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .recordBuyIn(
            sessionId: snapshot.session.id,
            playerId: playerId,
            amount: amount,
          );
    });
  }

  Future<void> _recordCashOut(
    BuildContext context,
    WidgetRef ref,
    SessionSnapshot snapshot,
    int unit,
  ) async {
    final l10n = AppLocalizations.of(context);
    final amount = await askAmount(
      context,
      title: l10n.cashOut,
      buyInUnit: unit,
    );
    if (amount == null || !context.mounted) return;
    await _run(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .recordCashOut(
            sessionId: snapshot.session.id,
            playerId: playerId,
            amount: amount,
          );
    });
  }

  Future<void> _correct(
    BuildContext context,
    WidgetRef ref,
    SessionSnapshot snapshot,
    LedgerEntry entry,
    int unit,
  ) async {
    final l10n = AppLocalizations.of(context);
    final amount = await askAmount(
      context,
      title: l10n.correctAmount,
      buyInUnit: unit,
      initialAmount: entry.amount.amount,
    );
    if (amount == null || !context.mounted) return;
    final reason = await askReason(context);
    if (reason == null || !context.mounted) return;
    await _run(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .replaceLedgerAmount(
            sessionId: snapshot.session.id,
            transactionId: entry.id,
            newAmount: amount,
            reason: reason,
          );
    });
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    await _run(context, ref, () {
      return ref.read(bankServiceProvider).removePlayer(sessionId, playerId);
    });
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      invalidateBank(ref, sessionId);
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }
}
