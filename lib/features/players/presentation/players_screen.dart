import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/ui.dart';
import 'player_picker.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final players = ref.watch(playersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPlayers)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addPlayer(context, ref),
        child: const Icon(Icons.add),
      ),
      body: players.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              message: l10n.playersEmpty,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final player = items[index];
              return AppListCard(
                onTap: () => _editPlayer(context, ref, player.id, player.name),
                child: ListTile(
                  leading: PlayerAvatar(name: player.name),
                  title: Text(player.name),
                  trailing: const Icon(Icons.edit_outlined),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }

  Future<void> _addPlayer(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = await askPlayerName(context, title: l10n.addPlayer);
    if (name == null || name.trim().isEmpty) return;
    try {
      await ref.read(bankServiceProvider).createPlayer(name);
      invalidateBank(ref);
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  Future<void> _editPlayer(
    BuildContext context,
    WidgetRef ref,
    String playerId,
    String currentName,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = await askPlayerName(
      context,
      title: l10n.editPlayer,
      initial: currentName,
    );
    if (name == null || name.trim().isEmpty) return;
    try {
      await ref.read(bankServiceProvider).updatePlayer(playerId, name);
      invalidateBank(ref);
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }
}
