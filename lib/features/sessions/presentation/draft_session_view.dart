import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/ui.dart';
import '../../players/presentation/player_picker.dart';
import '../../stages/domain/stage.dart';
import '../../stages/presentation/stage_form.dart';
import '../../stages/presentation/stage_labels.dart';
import '../domain/session_snapshot.dart';
import 'session_actions.dart';

class DraftSessionView extends ConsumerWidget {
  const DraftSessionView({
    super.key,
    required this.snapshot,
    required this.code,
  });

  final SessionSnapshot snapshot;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(snapshot.session.title ?? code)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SectionLabel(l10n.sessionInfo),
          AppListCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.buyInUnitLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(moneyText(context, snapshot.session.buyInUnit)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionLabel(l10n.tabPlayers),
          AppListCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final player in snapshot.players)
                  GestureDetector(
                    onTap: () => runSessionAction(context, ref, () {
                      return ref
                          .read(bankServiceProvider)
                          .removePlayer(snapshot.session.id, player.playerId);
                    }),
                    child: PlayerAvatar(name: player.name),
                  ),
                AddAvatarButton(onTap: () => _addPlayer(context, ref)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionLabel(
            l10n.gameStructure,
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _addStage(context, ref),
            ),
          ),
          AppListCard(
            child: Column(
              children: [
                if (snapshot.stages.isEmpty)
                  ListTile(title: Text(l10n.noStages)),
                for (final stage in snapshot.stages)
                  ListTile(
                    leading: Icon(
                      gameIconFor(stage.gameType.storageValue),
                      color: AppTheme.accent,
                    ),
                    title: Text(gameTypeLabel(l10n, stage.gameType)),
                    trailing: Text(stageLimitLabel(l10n, stage)),
                    onTap: () => _editStage(context, ref, stage),
                    onLongPress: () => runSessionAction(context, ref, () {
                      return ref
                          .read(bankServiceProvider)
                          .removeStage(snapshot.session.id, stage.id);
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionLabel(
            l10n.expenseBoxes,
            trailing: TextButton(
              onPressed: () => _addBox(context, ref),
              child: Text(l10n.edit),
            ),
          ),
          if (snapshot.boxes.isEmpty)
            Text(l10n.addBox)
          else
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.92,
              children: [
                for (final box in snapshot.boxes)
                  AppListCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => _setOwner(context, ref, box.id),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(boxIconFor(box.name), color: AppTheme.accent),
                        const SizedBox(height: 8),
                        Text(box.name, textAlign: TextAlign.center),
                        Text(
                          moneyNumber(context, box.target),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 24),
          PrimaryActionButton(
            label: l10n.startSession,
            onPressed: () => runSessionAction(context, ref, () {
              return ref
                  .read(bankServiceProvider)
                  .startSession(snapshot.session.id);
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _addPlayer(BuildContext context, WidgetRef ref) async {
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

  Future<void> _addStage(BuildContext context, WidgetRef ref) async {
    final draft = await askStage(context);
    if (draft == null || !context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .addStage(
            snapshot.session.id,
            gameType: draft.game,
            limitType: draft.limit,
            limitValue: draft.value,
          );
    });
  }

  Future<void> _editStage(
    BuildContext context,
    WidgetRef ref,
    Stage stage,
  ) async {
    final draft = await askStage(
      context,
      initial: StageDraft(
        game: stage.gameType,
        limit: stage.limitType,
        value: stage.limitValue,
      ),
    );
    if (draft == null || !context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .updateStage(
            snapshot.session.id,
            stage.id,
            gameType: draft.game,
            limitType: draft.limit,
            limitValue: draft.value,
          );
    });
  }

  Future<void> _addBox(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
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
              decoration: InputDecoration(labelText: l10n.target),
            ),
          ],
        ),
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
    if (saved != true || !context.mounted) {
      name.dispose();
      target.dispose();
      return;
    }
    try {
      final amount = MoneyFormatter.parse(target.text).amount;
      await runSessionAction(context, ref, () {
        return ref
            .read(bankServiceProvider)
            .addBox(snapshot.session.id, name.text, amount);
      });
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
    name.dispose();
    target.dispose();
  }

  Future<void> _setOwner(
    BuildContext context,
    WidgetRef ref,
    String boxId,
  ) async {
    final picked = await pickPlayer(
      context,
      players: [
        for (final player in snapshot.players)
          SessionPlayerOption(id: player.playerId, name: player.name),
      ],
      selectedId: boxOwnerId(snapshot, boxId),
      allowUnassigned: true,
    );
    if (picked == null || !context.mounted) return;
    await runSessionAction(context, ref, () {
      return ref
          .read(bankServiceProvider)
          .setBoxOwner(
            sessionId: snapshot.session.id,
            boxId: boxId,
            ownerPlayerId: picked.isEmpty ? null : picked,
          );
    });
  }
}
