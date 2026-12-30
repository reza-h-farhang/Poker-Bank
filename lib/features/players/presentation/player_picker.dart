import 'package:material_ui/material_ui.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../domain/player.dart';

Future<String?> pickPlayer(
  BuildContext context, {
  required List<SessionPlayerOption> players,
  String? selectedId,
  bool allowUnassigned = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return SimpleDialog(
        title: Text(l10n.selectPlayer),
        children: [
          if (allowUnassigned)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, ''),
              child: Text(l10n.unassigned),
            ),
          for (final player in players)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, player.id),
              child: Text(
                player.id == selectedId ? '• ${player.name}' : player.name,
              ),
            ),
        ],
      );
    },
  );
}

Future<String?> askPlayerName(
  BuildContext context, {
  required String title,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _PlayerNameDialog(title: title, initial: initial),
  );
}

class _PlayerNameDialog extends StatefulWidget {
  const _PlayerNameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<_PlayerNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.playerName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

final class SessionPlayerOption {
  const SessionPlayerOption({required this.id, required this.name});

  factory SessionPlayerOption.fromPlayer(Player player) =>
      SessionPlayerOption(id: player.id, name: player.name);

  final String id;
  final String name;
}
