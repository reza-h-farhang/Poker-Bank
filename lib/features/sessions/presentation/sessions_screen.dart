import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/session_display.dart';
import '../../dashboard/presentation/home_screen.dart';
import 'create_session_screen.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshots = ref.watch(sessionSnapshotsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSessions)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CreateSessionScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: snapshots.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.view_list_outlined,
              message: l10n.sessionsEmpty,
            );
          }
          final sessions = [for (final item in items) item.session];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final snapshot = items[index];
              return SessionSummaryTile(
                snapshot: snapshot,
                code: sessionDisplayCode(snapshot.session, sessions),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
