import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../domain/session_snapshot.dart';
import '../domain/session_status.dart';
import 'session_actions.dart';

class ExpensesView extends ConsumerStatefulWidget {
  const ExpensesView({
    super.key,
    required this.sessionId,
    this.embedded = false,
  });

  final String sessionId;
  final bool embedded;

  @override
  ConsumerState<ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends ConsumerState<ExpensesView> {
  final _amount = TextEditingController();
  String? _selectedBoxId;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(sessionSnapshotProvider(widget.sessionId));
    return live.when(
      loading: () => widget.embedded
          ? const Center(child: CircularProgressIndicator())
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => widget.embedded
          ? Center(child: Text('$error'))
          : Scaffold(body: Center(child: Text('$error'))),
      data: (snapshot) => _buildBody(context, snapshot),
    );
  }

  Widget _buildBody(BuildContext context, SessionSnapshot snapshot) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final target = Money.sum(snapshot.boxFunding.map((box) => box.target));
    final funded = Money.sum(snapshot.boxFunding.map((box) => box.funded));
    final remaining = target - funded;
    final percent = fundingPercent(funded.amount, target.amount);
    final canCollect =
        snapshot.session.status == SessionStatus.running ||
        snapshot.session.status == SessionStatus.review;
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        AppListCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.accent.withValues(alpha: 0.18),
                    child: const Icon(Icons.adjust, color: AppTheme.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.totalTarget,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          moneyText(context, target),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FundingBar(
                progress: target.isZero ? 0 : funded.amount / target.amount,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.collected,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          moneyNumber(context, funded),
                          style: const TextStyle(
                            color: AppTheme.winner,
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
                      Text(
                        l10n.remaining,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      Text(
                        moneyNumber(
                          context,
                          remaining.isNegative ? const Money.zero() : remaining,
                        ),
                        style: TextStyle(
                          color: remaining.isPositive
                              ? AppTheme.loser
                              : AppTheme.winner,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '$percent%',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionLabel(l10n.expenseBoxes),
        AppListCard(
          child: Column(
            children: [
              for (final box in snapshot.boxFunding)
                ListTile(
                  selected: _selectedBoxId == box.boxId,
                  leading: Icon(boxIconFor(box.name), color: AppTheme.accent),
                  title: Text(box.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${moneyNumber(context, box.funded)} / ${moneyNumber(context, box.target)}',
                      ),
                      const SizedBox(height: 6),
                      FundingBar(
                        progress: box.target.isZero
                            ? 0
                            : box.funded.amount / box.target.amount,
                      ),
                    ],
                  ),
                  trailing: box.isFunded
                      ? const Icon(Icons.check_circle, color: AppTheme.winner)
                      : Icon(
                          Icons.radio_button_unchecked,
                          color: scheme.onSurfaceVariant,
                        ),
                  onTap: () => setState(() => _selectedBoxId = box.boxId),
                  onLongPress: snapshot.session.isLocked
                      ? null
                      : () => _boxMenu(context, box.boxId, box.target.amount),
                ),
            ],
          ),
        ),
        if (canCollect) ...[
          const SizedBox(height: 18),
          Text(
            l10n.registerCollection,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.enterReceivedAmount,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: l10n.amountLabel,
                    suffixText: l10n.currencyToman,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 88,
                child: FilledButton(
                  onPressed: _addCollection,
                  child: Text(l10n.add),
                ),
              ),
            ],
          ),
        ],
        if (snapshot.session.status == SessionStatus.review) ...[
          const SizedBox(height: 12),
          for (final box in snapshot.boxFunding)
            if (!box.isFunded)
              ListTile(
                title: Text('${l10n.coverShortfall}: ${box.name}'),
                onTap: () =>
                    coverBoxShortfall(context, ref, snapshot, box.boxId),
              ),
        ],
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabExpenses),
        actions: [
          if (!snapshot.session.isLocked)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                final boxId =
                    _selectedBoxId ??
                    (snapshot.boxFunding.isEmpty
                        ? null
                        : snapshot.boxFunding.first.boxId);
                if (boxId == null) return;
                final box = snapshot.boxFunding.firstWhere(
                  (item) => item.boxId == boxId,
                );
                editBoxTargetAmount(
                  context,
                  ref,
                  snapshot,
                  boxId,
                  box.target.amount,
                );
              },
            ),
        ],
      ),
      body: body,
    );
  }

  Future<void> _addCollection() async {
    final l10n = AppLocalizations.of(context);
    final boxId = _selectedBoxId;
    if (boxId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.selectBox)));
      return;
    }
    try {
      final amount = MoneyFormatter.parse(_amount.text).amount;
      final snapshot = await ref
          .read(bankServiceProvider)
          .load(widget.sessionId);
      if (!mounted) return;
      await collectIntoBox(
        context,
        ref,
        snapshot,
        boxId: boxId,
        presetAmount: amount,
      );
      _amount.clear();
    } catch (error) {
      if (mounted) showError(context, error);
    }
  }

  Future<void> _boxMenu(BuildContext context, String boxId, int target) async {
    final l10n = AppLocalizations.of(context);
    final snapshot = await ref.read(bankServiceProvider).load(widget.sessionId);
    if (!context.mounted) return;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(l10n.editTarget),
            onTap: () => Navigator.pop(context, 'target'),
          ),
          if (snapshot.session.status == SessionStatus.review)
            ListTile(
              title: Text(l10n.allocateBox),
              onTap: () => Navigator.pop(context, 'allocate'),
            ),
          if (snapshot.session.status == SessionStatus.review)
            ListTile(
              title: Text(l10n.coverShortfall),
              onTap: () => Navigator.pop(context, 'cover'),
            ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'target') {
      await editBoxTargetAmount(context, ref, snapshot, boxId, target);
    } else if (choice == 'allocate') {
      await allocateExpenseBox(context, ref, snapshot, boxId, target);
    } else if (choice == 'cover') {
      await coverBoxShortfall(context, ref, snapshot, boxId);
    }
  }
}
