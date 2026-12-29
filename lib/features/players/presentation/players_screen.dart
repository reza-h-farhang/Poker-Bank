import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/ui.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final players = ref.watch(playersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPlayers)),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final controller = TextEditingController();
          final name = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.addPlayer),
              content: TextField(
                controller: controller,
                decoration: InputDecoration(labelText: l10n.playerName),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, controller.text),
                  child: Text(l10n.save),
                ),
              ],
            ),
          );
          controller.dispose();
          if (name == null || name.trim().isEmpty) return;
          try {
            await ref.read(bankServiceProvider).createPlayer(name);
            invalidateBank(ref);
          } catch (error) {
            if (context.mounted) showError(context, error);
          }
        },
        child: const Icon(Icons.add),
      ),
      body: players.when(
        data: (items) {
          if (items.isEmpty) return Center(child: Text(l10n.playersEmpty));
          return ListView(
            children: [
              for (final player in items) ListTile(title: Text(player.name)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
