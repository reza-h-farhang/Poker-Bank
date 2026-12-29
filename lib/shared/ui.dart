import 'package:material_ui/material_ui.dart';

import '../core/errors/domain_exception.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/money/money.dart';
import '../core/money/money_formatter.dart';
import '../features/sessions/domain/session_status.dart';
import '../features/settlement/domain/settlement.dart';

String moneyText(BuildContext context, Money money) {
  final l10n = AppLocalizations.of(context);
  return MoneyFormatter(Localizations.localeOf(context).languageCode)
      .format(money, currencyLabel: l10n.currencyToman);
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

Future<int?> askAmount(
  BuildContext context, {
  required String title,
  bool requireReason = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final amount = TextEditingController();
  final reason = TextEditingController();
  final result = await showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '${l10n.amountLabel} (${l10n.currencyToman})',
            ),
          ),
          if (requireReason)
            TextField(
              controller: reason,
              decoration: InputDecoration(labelText: l10n.reasonLabel),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            try {
              final parsed = MoneyFormatter.parse(amount.text);
              if (requireReason && reason.text.trim().isEmpty) return;
              Navigator.pop(context, parsed.amount);
            } on DomainException {
              return;
            }
          },
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  amount.dispose();
  reason.dispose();
  return result;
}

Future<({int amount, String reason})?> askAmountWithReason(
  BuildContext context, {
  required String title,
}) async {
  final l10n = AppLocalizations.of(context);
  final amount = TextEditingController();
  final reason = TextEditingController();
  final result = await showDialog<({int amount, String reason})>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '${l10n.amountLabel} (${l10n.currencyToman})',
            ),
          ),
          TextField(
            controller: reason,
            decoration: InputDecoration(labelText: l10n.reasonLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            try {
              final parsed = MoneyFormatter.parse(amount.text);
              if (reason.text.trim().isEmpty) return;
              Navigator.pop(context, (
                amount: parsed.amount,
                reason: reason.text.trim(),
              ));
            } on DomainException {
              return;
            }
          },
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  amount.dispose();
  reason.dispose();
  return result;
}
