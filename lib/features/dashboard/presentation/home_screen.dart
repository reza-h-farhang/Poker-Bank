import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/ui.dart';
import '../../sessions/domain/session_status.dart';
import '../../sessions/presentation/create_session_screen.dart';
import '../../sessions/presentation/session_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessions = ref.watch(sessionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CreateSessionScreen()),
        ),
        label: Text(l10n.newSession),
        icon: const Icon(Icons.add),
      ),
      body: sessions.when(
        data: (items) {
          final active = items.where(
            (session) =>
                session.status == SessionStatus.running ||
                session.status == SessionStatus.review ||
                session.status == SessionStatus.draft,
          );
          if (active.isEmpty) {
            return Center(child: Text(l10n.homeEmpty));
          }
          final session = active.first;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: ListTile(
                  title: Text(session.title ?? l10n.openSession),
                  subtitle: Text(statusLabel(l10n, session.status)),
                  trailing: Text(moneyText(context, session.buyInUnit)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SessionScreen(sessionId: session.id),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
