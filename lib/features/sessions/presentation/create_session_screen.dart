import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money_formatter.dart';
import '../../../shared/ui.dart';
import '../../stages/domain/stage.dart';
import 'session_screen.dart';

class CreateSessionScreen extends ConsumerStatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  ConsumerState<CreateSessionScreen> createState() =>
      _CreateSessionScreenState();
}

class _CreateSessionScreenState extends ConsumerState<CreateSessionScreen> {
  final _title = TextEditingController();
  final _buyIn = TextEditingController(text: '500000');
  final _players = TextEditingController();
  final _boxName = TextEditingController();
  final _boxTarget = TextEditingController();
  final _feePercent = TextEditingController(text: '0');
  final _feeMin = TextEditingController(text: '0');
  final _feeMax = TextEditingController(text: '0');
  bool _stopWhenFunded = true;
  bool _partialCashOut = true;
  final _boxes = <({String name, int target})>[];

  @override
  void dispose() {
    _title.dispose();
    _buyIn.dispose();
    _players.dispose();
    _boxName.dispose();
    _boxTarget.dispose();
    _feePercent.dispose();
    _feeMin.dispose();
    _feeMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newSession)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.sessionTitle),
          ),
          TextField(
            controller: _buyIn,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '${l10n.buyInUnitLabel} (${l10n.currencyToman})',
            ),
          ),
          TextField(
            controller: _players,
            decoration: InputDecoration(
              labelText: l10n.playerName,
              hintText: 'Ali, Sara',
            ),
          ),
          TextField(
            controller: _feePercent,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.feePercent),
          ),
          TextField(
            controller: _feeMin,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.feeMin),
          ),
          TextField(
            controller: _feeMax,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.feeMax),
          ),
          SwitchListTile(
            title: Text(l10n.stopWhenFunded),
            value: _stopWhenFunded,
            onChanged: (value) => setState(() => _stopWhenFunded = value),
          ),
          SwitchListTile(
            title: Text(l10n.allowPartialCashOut),
            value: _partialCashOut,
            onChanged: (value) => setState(() => _partialCashOut = value),
          ),
          const SizedBox(height: 12),
          Text(l10n.addBox, style: Theme.of(context).textTheme.titleMedium),
          TextField(
            controller: _boxName,
            decoration: InputDecoration(labelText: l10n.boxName),
          ),
          TextField(
            controller: _boxTarget,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.target),
          ),
          TextButton(
            onPressed: () {
              try {
                final target = MoneyFormatter.parse(_boxTarget.text).amount;
                setState(() {
                  _boxes.add((name: _boxName.text.trim(), target: target));
                  _boxName.clear();
                  _boxTarget.clear();
                });
              } catch (error) {
                showError(context, error);
              }
            },
            child: Text(l10n.addBox),
          ),
          for (final box in _boxes) Text('${box.name}: ${box.target}'),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    try {
      final session = await ref
          .read(bankServiceProvider)
          .createSession(
            title: _title.text,
            buyInUnit: MoneyFormatter.parse(_buyIn.text).amount,
            playerNames: [
              for (final name in _players.text.split(','))
                if (name.trim().isNotEmpty) name.trim(),
            ],
            stages: const [
              (game: GameType.holdem, limit: StageLimitType.none, value: null),
            ],
            boxes: _boxes,
            feePercent: int.parse(
              _feePercent.text.trim().isEmpty ? '0' : _feePercent.text,
            ),
            feeMin: MoneyFormatter.parse(
              _feeMin.text.trim().isEmpty ? '0' : _feeMin.text,
            ).amount,
            feeMax: MoneyFormatter.parse(
              _feeMax.text.trim().isEmpty ? '0' : _feeMax.text,
            ).amount,
            stopWhenFunded: _stopWhenFunded,
            allowPartialCashOut: _partialCashOut,
          );
      invalidateBank(ref);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SessionScreen(sessionId: session.id),
        ),
      );
    } catch (error) {
      if (mounted) showError(context, error);
    }
  }
}
