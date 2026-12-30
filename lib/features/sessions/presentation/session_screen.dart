import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/session_display.dart';
import '../../../shared/ui.dart';
import '../domain/session_status.dart';
import 'active_session_view.dart';
import 'draft_session_view.dart';
import 'session_actions.dart';
import 'session_details_view.dart';
import 'settlement_view.dart';

class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(sessionSnapshotProvider(sessionId));
    final sessions = ref.watch(sessionsProvider).value ?? const [];
    return snapshot.when(
      data: (data) {
        final code = sessionDisplayCode(data.session, sessions);
        return switch (data.session.status) {
          SessionStatus.draft => DraftSessionView(snapshot: data, code: code),
          SessionStatus.running => ActiveSessionView(
            snapshot: data,
            code: code,
          ),
          SessionStatus.review => SettlementView(snapshot: data),
          SessionStatus.settled || SessionStatus.archived => SessionDetailsView(
            snapshot: data,
            code: code,
            onMenu: () => _settledMenu(context, ref, data.session.status),
          ),
        };
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(body: Center(child: Text('$error'))),
    );
  }

  Future<void> _settledMenu(
    BuildContext context,
    WidgetRef ref,
    SessionStatus status,
  ) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == SessionStatus.settled)
            ListTile(
              title: Text(l10n.archiveSession),
              onTap: () => Navigator.pop(context, 'archive'),
            ),
          if (status == SessionStatus.settled)
            ListTile(
              title: Text(l10n.reopenSession),
              onTap: () => Navigator.pop(context, 'reopen'),
            ),
          ListTile(
            title: Text(l10n.exportJson),
            onTap: () => Navigator.pop(context, 'json'),
          ),
          ListTile(
            title: Text(l10n.exportCsv),
            onTap: () => Navigator.pop(context, 'csv'),
          ),
          ListTile(
            title: Text(l10n.exportPdf),
            onTap: () => Navigator.pop(context, 'pdf'),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'archive':
        await runSessionAction(context, ref, () {
          return ref.read(bankServiceProvider).archiveSession(sessionId);
        });
      case 'reopen':
        final reason = await askReason(context);
        if (reason == null || !context.mounted) return;
        await runSessionAction(context, ref, () {
          return ref.read(bankServiceProvider).reopenSession(sessionId, reason);
        });
      case 'json' || 'csv' || 'pdf':
        await exportSession(context, ref, choice);
    }
  }
}
