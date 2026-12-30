import 'package:material_ui/material_ui.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../domain/stage.dart';

class StageDraft {
  const StageDraft({required this.game, required this.limit, this.value});

  final GameType game;
  final StageLimitType limit;
  final int? value;
}

Future<StageDraft?> askStage(
  BuildContext context, {
  StageDraft? initial,
}) async {
  return showDialog<StageDraft>(
    context: context,
    builder: (context) => _StageFormDialog(initial: initial),
  );
}

class _StageFormDialog extends StatefulWidget {
  const _StageFormDialog({this.initial});

  final StageDraft? initial;

  @override
  State<_StageFormDialog> createState() => _StageFormDialogState();
}

class _StageFormDialogState extends State<_StageFormDialog> {
  late GameType _game;
  late StageLimitType _limit;
  late final TextEditingController _value;

  @override
  void initState() {
    super.initState();
    _game = widget.initial?.game ?? GameType.holdem;
    _limit = widget.initial?.limit ?? StageLimitType.duration;
    _value = TextEditingController(
      text: widget.initial?.value?.toString() ?? '40',
    );
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial == null ? l10n.addStage : l10n.editStage),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<GameType>(
            initialValue: _game,
            decoration: InputDecoration(labelText: l10n.gameType),
            items: [
              DropdownMenuItem(
                value: GameType.holdem,
                child: Text(l10n.holdem),
              ),
              DropdownMenuItem(value: GameType.omaha, child: Text(l10n.omaha)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _game = value);
            },
          ),
          DropdownButtonFormField<StageLimitType>(
            initialValue: _limit,
            decoration: InputDecoration(labelText: l10n.limitType),
            items: [
              DropdownMenuItem(
                value: StageLimitType.duration,
                child: Text(l10n.duration),
              ),
              DropdownMenuItem(
                value: StageLimitType.hands,
                child: Text(l10n.hands),
              ),
              DropdownMenuItem(
                value: StageLimitType.none,
                child: Text(l10n.noLimit),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _limit = value);
            },
          ),
          if (_limit != StageLimitType.none)
            TextField(
              controller: _value,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _limit == StageLimitType.duration
                    ? l10n.minutes
                    : l10n.hands,
              ),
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
            if (_limit == StageLimitType.none) {
              Navigator.pop(context, StageDraft(game: _game, limit: _limit));
              return;
            }
            final parsed = int.tryParse(_value.text.trim());
            if (parsed == null || parsed <= 0) return;
            Navigator.pop(
              context,
              StageDraft(game: _game, limit: _limit, value: parsed),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
