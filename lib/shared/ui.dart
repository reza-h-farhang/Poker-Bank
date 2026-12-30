import 'package:material_ui/material_ui.dart';

import '../core/errors/domain_exception.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/money/money.dart';
import '../core/money/money_formatter.dart';
import '../core/utils/app_datetime.dart';
import '../features/sessions/domain/session_status.dart';
import '../features/settlement/domain/settlement.dart';
import 'app_widgets.dart';

String moneyText(BuildContext context, Money money) {
  final l10n = AppLocalizations.of(context);
  return MoneyFormatter(Localizations.localeOf(context).languageCode)
      .format(money, currencyLabel: l10n.currencyToman);
}

String moneyNumber(BuildContext context, Money money) {
  return MoneyFormatter(Localizations.localeOf(context).languageCode)
      .formatNumber(money.amount);
}

String signedMoneyNumber(BuildContext context, Money money) {
  final number = moneyNumber(context, money.abs());
  if (money.isPositive) return '+$number';
  if (money.isNegative) return '-$number';
  return number;
}

String localTimeText(BuildContext context, DateTime storedUtc) {
  return formatLocalDateTime(
    storedUtc,
    Localizations.localeOf(context).languageCode,
  );
}

String localClockText(BuildContext context, DateTime storedUtc) {
  return formatLocalTime(
    storedUtc,
    Localizations.localeOf(context).languageCode,
  );
}

String localDateText(BuildContext context, DateTime storedUtc) {
  return formatLocalDate(
    storedUtc,
    Localizations.localeOf(context).languageCode,
  );
}

Widget coloredMoney(
  BuildContext context,
  Money money, {
  required PlayerResultStatus status,
}) {
  return Text(
    moneyText(context, money),
    style: Theme.of(context).textTheme.titleMedium?.copyWith(
      color: resultColor(context, status),
      fontWeight: FontWeight.w700,
    ),
  );
}

String statusLabel(AppLocalizations l10n, SessionStatus status) =>
    switch (status) {
      SessionStatus.draft => l10n.statusDraft,
      SessionStatus.running => l10n.statusRunning,
      SessionStatus.review => l10n.statusReview,
      SessionStatus.settled => l10n.statusSettled,
      SessionStatus.archived => l10n.statusArchived,
    };

String resultLabel(AppLocalizations l10n, PlayerResultStatus status) =>
    switch (status) {
      PlayerResultStatus.winner => l10n.winner,
      PlayerResultStatus.loser => l10n.loser,
      PlayerResultStatus.even => l10n.even,
    };

void showError(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  final message = error is DomainException ? error.message : l10n.errorGeneric;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

List<int> buyInQuickAmounts(int buyInUnit, {int count = 4}) {
  if (buyInUnit <= 0) return const [];
  return [for (var i = 1; i <= count; i++) buyInUnit * i];
}

Widget amountChips({
  required BuildContext context,
  required TextEditingController controller,
  required int buyInUnit,
  List<int> extra = const [],
  VoidCallback? onChanged,
}) {
  final amounts = <int>{
    ...buyInQuickAmounts(buyInUnit),
    ...extra.where((value) => value > 0),
  }.toList()..sort();
  if (amounts.isEmpty) return const SizedBox.shrink();
  final formatter = MoneyFormatter(
    Localizations.localeOf(context).languageCode,
  );
  return Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final amount in amounts)
          ActionChip(
            label: Text(formatter.formatNumber(amount)),
            onPressed: () {
              controller.text = '$amount';
              onChanged?.call();
            },
          ),
      ],
    ),
  );
}

Future<int?> askAmount(
  BuildContext context, {
  required String title,
  bool requireReason = false,
  int? buyInUnit,
  List<int> extraAmounts = const [],
  int? initialAmount,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _AmountDialog(
      title: title,
      requireReason: requireReason,
      buyInUnit: buyInUnit,
      extraAmounts: extraAmounts,
      initialAmount: initialAmount,
    ),
  );
}

Future<({int amount, String reason})?> askAmountWithReason(
  BuildContext context, {
  required String title,
  int? buyInUnit,
}) {
  return showDialog<({int amount, String reason})>(
    context: context,
    builder: (context) =>
        _AmountReasonDialog(title: title, buyInUnit: buyInUnit),
  );
}

Future<String?> askReason(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (context) => const _ReasonDialog(),
  );
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.requireReason,
    required this.extraAmounts,
    this.buyInUnit,
    this.initialAmount,
  });

  final String title;
  final bool requireReason;
  final int? buyInUnit;
  final List<int> extraAmounts;
  final int? initialAmount;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final TextEditingController _amount;
  late final TextEditingController _reason;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.initialAmount == null ? '' : '${widget.initialAmount}',
    );
    _reason = TextEditingController();
  }

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${l10n.amountLabel} (${l10n.currencyToman})',
              ),
            ),
            if (widget.buyInUnit != null)
              amountChips(
                context: context,
                controller: _amount,
                buyInUnit: widget.buyInUnit!,
                extra: widget.extraAmounts,
              ),
            if (widget.requireReason)
              TextField(
                controller: _reason,
                decoration: InputDecoration(labelText: l10n.reasonLabel),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            try {
              final parsed = MoneyFormatter.parse(_amount.text);
              if (widget.requireReason && _reason.text.trim().isEmpty) return;
              Navigator.pop(context, parsed.amount);
            } on DomainException {
              return;
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _AmountReasonDialog extends StatefulWidget {
  const _AmountReasonDialog({required this.title, this.buyInUnit});

  final String title;
  final int? buyInUnit;

  @override
  State<_AmountReasonDialog> createState() => _AmountReasonDialogState();
}

class _AmountReasonDialogState extends State<_AmountReasonDialog> {
  late final TextEditingController _amount;
  late final TextEditingController _reason;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController();
    _reason = TextEditingController();
  }

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${l10n.amountLabel} (${l10n.currencyToman})',
              ),
            ),
            if (widget.buyInUnit != null)
              amountChips(
                context: context,
                controller: _amount,
                buyInUnit: widget.buyInUnit!,
              ),
            TextField(
              controller: _reason,
              decoration: InputDecoration(labelText: l10n.reasonLabel),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            try {
              final parsed = MoneyFormatter.parse(_amount.text);
              if (_reason.text.trim().isEmpty) return;
              Navigator.pop(context, (
                amount: parsed.amount,
                reason: _reason.text.trim(),
              ));
            } on DomainException {
              return;
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  late final TextEditingController _reason;

  @override
  void initState() {
    super.initState();
    _reason = TextEditingController();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.reasonLabel),
      content: TextField(controller: _reason),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final reason = _reason.text.trim();
            Navigator.pop(context, reason.isEmpty ? null : reason);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
