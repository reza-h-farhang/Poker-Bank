import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money_formatter.dart';
import '../../../shared/ui.dart';
import '../../players/domain/player.dart';
import '../../players/presentation/player_picker.dart';
import '../domain/session_snapshot.dart';
import 'session_screen.dart';

Future<void> runSessionAction(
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

Future<void> exportSession(
  BuildContext context,
  WidgetRef ref,
  String kind,
) async {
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

Future<String?> pickSessionPlayer(
  BuildContext context,
  SessionSnapshot snapshot, {
  String? selectedId,
}) {
  return pickPlayer(
    context,
    players: [
      for (final player in snapshot.players)
        SessionPlayerOption(id: player.playerId, name: player.name),
    ],
    selectedId: selectedId,
  );
}

Future<void> recordPlayerBuyIn(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String playerId,
) async {
  final l10n = AppLocalizations.of(context);
  final amount = await askAmount(
    context,
    title: l10n.addTopUp,
    buyInUnit: snapshot.session.buyInUnit.amount,
  );
  if (amount == null || !context.mounted) return;
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .recordBuyIn(
          sessionId: snapshot.session.id,
          playerId: playerId,
          amount: amount,
        );
  });
}

Future<void> recordPlayerCashOut(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String playerId,
) async {
  final l10n = AppLocalizations.of(context);
  final amount = await askAmount(
    context,
    title: l10n.cashOut,
    buyInUnit: snapshot.session.buyInUnit.amount,
  );
  if (amount == null || !context.mounted) return;
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .recordCashOut(
          sessionId: snapshot.session.id,
          playerId: playerId,
          amount: amount,
        );
  });
}

Future<void> collectIntoBox(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot, {
  required String boxId,
  int? presetAmount,
}) async {
  final l10n = AppLocalizations.of(context);
  final funding = snapshot.boxFunding.firstWhere((item) => item.boxId == boxId);
  final amount =
      presetAmount ??
      await askAmount(
        context,
        title: l10n.collectExpense,
        buyInUnit: snapshot.session.buyInUnit.amount,
        extraAmounts: [
          if (funding.remaining.isPositive) funding.remaining.amount,
        ],
      );
  if (amount == null || !context.mounted) return;
  var overrideTarget = false;
  String? reason;
  if (amount > funding.remaining.amount) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.collectExpense),
        content: Text(l10n.overrideCollection),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    reason = await askReason(context);
    if (reason == null || !context.mounted) return;
    overrideTarget = true;
  }
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .collectExpense(
          sessionId: snapshot.session.id,
          boxId: boxId,
          amount: amount,
          overrideTarget: overrideTarget,
          reason: reason,
        );
  });
}

Future<void> coverBoxShortfall(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String boxId,
) async {
  final l10n = AppLocalizations.of(context);
  final input = await askAmountWithReason(
    context,
    title: l10n.coverShortfall,
    buyInUnit: snapshot.session.buyInUnit.amount,
  );
  if (input == null || !context.mounted) return;
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .coverShortfall(
          sessionId: snapshot.session.id,
          boxId: boxId,
          amount: input.amount,
          reason: input.reason,
        );
  });
}

Future<void> editBoxTargetAmount(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String boxId,
  int currentTarget,
) async {
  final l10n = AppLocalizations.of(context);
  final input = await askAmountWithReason(
    context,
    title: l10n.editTarget,
    buyInUnit: snapshot.session.buyInUnit.amount,
  );
  if (input == null || !context.mounted) return;
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .editBoxTarget(
          sessionId: snapshot.session.id,
          boxId: boxId,
          target: input.amount,
          reason: input.reason,
        );
  });
}

String? boxOwnerId(SessionSnapshot snapshot, String boxId) {
  for (final box in snapshot.boxes) {
    if (box.id == boxId) return box.ownerPlayerId;
  }
  return null;
}

String boxNameOf(SessionSnapshot snapshot, String boxId) {
  for (final box in snapshot.boxes) {
    if (box.id == boxId) return box.name;
  }
  return boxId;
}

Future<void> allocateExpenseBox(
  BuildContext context,
  WidgetRef ref,
  SessionSnapshot snapshot,
  String boxId,
  int target,
) async {
  if (snapshot.players.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  final ownerId = boxOwnerId(snapshot, boxId);
  final choice = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(l10n.assignWholeBox),
          onTap: () => Navigator.pop(context, 'whole'),
        ),
        ListTile(
          title: Text(l10n.splitAmongPlayers),
          onTap: () => Navigator.pop(context, 'split'),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'whole') {
    final picked = await pickSessionPlayer(
      context,
      snapshot,
      selectedId: ownerId,
    );
    if (picked == null || !context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .allocateBox(
            sessionId: snapshot.session.id,
            boxId: boxId,
            amountsByPlayer: {
              for (final player in snapshot.players)
                player.playerId: player.playerId == picked ? target : 0,
            },
          );
    });
    return;
  }
  final amounts = await showDialog<Map<String, int>>(
    context: context,
    builder: (context) => SplitAllocateDialog(
      players: snapshot.players,
      target: target,
      ownerId: ownerId,
    ),
  );
  if (amounts == null || !context.mounted) return;
  await runSessionAction(context, ref, () {
    return ref
        .read(bankServiceProvider)
        .allocateBox(
          sessionId: snapshot.session.id,
          boxId: boxId,
          amountsByPlayer: amounts,
        );
  });
}

class SplitAllocateDialog extends StatefulWidget {
  const SplitAllocateDialog({
    super.key,
    required this.players,
    required this.target,
    required this.ownerId,
  });

  final List<SessionPlayer> players;
  final int target;
  final String? ownerId;

  @override
  State<SplitAllocateDialog> createState() => _SplitAllocateDialogState();
}

class _SplitAllocateDialogState extends State<SplitAllocateDialog> {
  late final Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final defaultOwner =
        widget.ownerId ??
        (widget.players.isEmpty ? null : widget.players.first.playerId);
    _controllers = {
      for (final player in widget.players)
        player.playerId: TextEditingController(
          text: player.playerId == defaultOwner ? '${widget.target}' : '0',
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.allocateBox),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final player in widget.players)
            TextField(
              controller: _controllers[player.playerId],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: player.name),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () {
            try {
              Navigator.pop(context, {
                for (final player in widget.players)
                  player.playerId: MoneyFormatter.parse(
                    _controllers[player.playerId]!.text,
                  ).amount,
              });
            } catch (_) {
              return;
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
