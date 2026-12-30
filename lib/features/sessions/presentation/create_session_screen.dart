import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/ui.dart';
import '../../players/domain/player.dart';
import '../../players/presentation/player_picker.dart';
import '../../stages/domain/stage.dart';
import '../../stages/presentation/stage_form.dart';
import '../../stages/presentation/stage_labels.dart';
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
  final _feePercent = TextEditingController(text: '0');
  final _feeMin = TextEditingController(text: '0');
  final _feeMax = TextEditingController(text: '0');
  bool _stopWhenFunded = true;
  bool _partialCashOut = true;
  final _selectedPlayerIds = <String>{};
  final _stages = <StageDraft>[];
  final _boxes = <({String name, int target, String? ownerPlayerId})>[];

  int get _buyInUnit {
    try {
      return MoneyFormatter.parse(_buyIn.text).amount;
    } catch (_) {
      return 0;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _buyIn.dispose();
    _feePercent.dispose();
    _feeMin.dispose();
    _feeMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final players = ref.watch(playersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newSession),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.save_outlined)),
        ],
      ),
      body: players.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (profiles) {
          final selected = [
            for (final player in profiles)
              if (_selectedPlayerIds.contains(player.id)) player,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SectionLabel(l10n.sessionInfo),
              TextField(
                controller: _title,
                decoration: InputDecoration(labelText: l10n.sessionTitle),
              ),
              const SizedBox(height: 12),
              AppListCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.buyInUnitLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.minimumBuyIn(
                              _buyInUnit > 0
                                  ? moneyNumber(context, Money(_buyInUnit))
                                  : '—',
                            ),
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _buyIn,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.end,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.currencyToman),
                  ],
                ),
              ),
              amountChips(
                context: context,
                controller: _buyIn,
                buyInUnit: 500000,
                extra: const [100000, 200000, 250000, 1000000],
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 18),
              SectionLabel(
                l10n.tabPlayers,
                trailing: Text(
                  '${selected.length}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              AppListCard(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final player in selected)
                      GestureDetector(
                        onTap: () => setState(
                          () => _selectedPlayerIds.remove(player.id),
                        ),
                        child: PlayerAvatar(name: player.name),
                      ),
                    AddAvatarButton(onTap: () => _addPlayer(context, profiles)),
                  ],
                ),
              ),
              if (profiles.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.createProfilesFirst),
                ),
              const SizedBox(height: 18),
              SectionLabel(
                l10n.gameStructure,
                icon: Icons.info_outline,
                trailing: IconButton(
                  onPressed: () async {
                    final stage = await askStage(context);
                    if (stage == null) return;
                    setState(() => _stages.add(stage));
                  },
                  icon: const Icon(Icons.add),
                ),
              ),
              if (_stages.isEmpty)
                Text(l10n.noStages)
              else
                AppListCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < _stages.length; i++)
                        ListTile(
                          leading: Icon(
                            gameIconFor(_stages[i].game.storageValue),
                            color: AppTheme.accent,
                          ),
                          title: Text(gameTypeLabel(l10n, _stages[i].game)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _stages[i].limit == StageLimitType.none
                                    ? l10n.noLimit
                                    : '${_stages[i].value ?? ''} ${_stages[i].limit == StageLimitType.hands ? l10n.hands : l10n.minutes}',
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () async {
                            final edited = await askStage(
                              context,
                              initial: _stages[i],
                            );
                            if (edited == null) return;
                            setState(() => _stages[i] = edited);
                          },
                          onLongPress: () =>
                              setState(() => _stages.removeAt(i)),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              SectionLabel(
                l10n.expenseBoxes,
                trailing: TextButton(
                  onPressed: () => _editBoxes(context, selected),
                  child: Text(l10n.edit),
                ),
              ),
              if (_boxes.isEmpty)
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
                    for (final box in _boxes)
                      AppListCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(boxIconFor(box.name), color: AppTheme.accent),
                            const SizedBox(height: 8),
                            Text(
                              box.name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              moneyNumber(context, Money(box.target)),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 18),
              SectionLabel(l10n.collectionPolicy),
              TextField(
                controller: _feePercent,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.feePercent),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _feeMin,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.feeMin),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _feeMax,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.feeMax),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.stopWhenFunded),
                value: _stopWhenFunded,
                onChanged: (value) => setState(() => _stopWhenFunded = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.allowPartialCashOut),
                value: _partialCashOut,
                onChanged: (value) => setState(() => _partialCashOut = value),
              ),
              const SizedBox(height: 20),
              PrimaryActionButton(label: l10n.createSession, onPressed: _save),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addPlayer(BuildContext context, List<Player> profiles) async {
    final l10n = AppLocalizations.of(context);
    final available = [
      for (final player in profiles)
        if (!_selectedPlayerIds.contains(player.id))
          SessionPlayerOption.fromPlayer(player),
    ];
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(l10n.newPlayer),
            onTap: () => Navigator.pop(context, 'new'),
          ),
          for (final player in available)
            ListTile(
              leading: PlayerAvatar(name: player.name, size: 32),
              title: Text(player.name),
              onTap: () => Navigator.pop(context, player.id),
            ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'new') {
      await _createProfile(context);
      return;
    }
    setState(() => _selectedPlayerIds.add(choice));
  }

  Future<void> _createProfile(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = await askPlayerName(context, title: l10n.newPlayer);
    if (name == null || name.trim().isEmpty) return;
    try {
      final player = await ref.read(bankServiceProvider).createPlayer(name);
      invalidateBank(ref);
      setState(() => _selectedPlayerIds.add(player.id));
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  Future<void> _editBoxes(BuildContext context, List<Player> selected) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final target = TextEditingController();
    String? ownerId;
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.addBox,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: name,
                    decoration: InputDecoration(labelText: l10n.boxName),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: target,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.target),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.boxOwner),
                    subtitle: Text(
                      _ownerName(selected, ownerId) ?? l10n.unassigned,
                    ),
                    onTap: selected.isEmpty
                        ? null
                        : () async {
                            final picked = await pickPlayer(
                              context,
                              players: [
                                for (final player in selected)
                                  SessionPlayerOption.fromPlayer(player),
                              ],
                              selectedId: ownerId,
                              allowUnassigned: true,
                            );
                            if (picked == null) return;
                            setModal(() {
                              ownerId = picked.isEmpty ? null : picked;
                            });
                          },
                  ),
                  for (var i = 0; i < _boxes.length; i++)
                    ListTile(
                      title: Text(_boxes[i].name),
                      subtitle: Text('${_boxes[i].target}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() => _boxes.removeAt(i));
                          setModal(() {});
                        },
                      ),
                    ),
                  PrimaryActionButton(
                    label: l10n.add,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (added != true) {
      name.dispose();
      target.dispose();
      return;
    }
    try {
      if (name.text.trim().isEmpty && target.text.trim().isEmpty) {
        name.dispose();
        target.dispose();
        return;
      }
      final amount = MoneyFormatter.parse(target.text).amount;
      setState(() {
        _boxes.add((
          name: name.text.trim(),
          target: amount,
          ownerPlayerId: ownerId,
        ));
      });
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
    name.dispose();
    target.dispose();
  }

  String? _ownerName(List<Player> selected, String? ownerId) {
    if (ownerId == null) return null;
    for (final player in selected) {
      if (player.id == ownerId) return player.name;
    }
    return null;
  }

  Future<void> _save() async {
    try {
      final session = await ref
          .read(bankServiceProvider)
          .createSession(
            title: _title.text,
            buyInUnit: MoneyFormatter.parse(_buyIn.text).amount,
            playerIds: _selectedPlayerIds.toList(),
            stages: [
              for (final stage in _stages)
                (game: stage.game, limit: stage.limit, value: stage.value),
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
