import '../../../core/localization/generated/app_localizations.dart';
import '../domain/stage.dart';

String gameTypeLabel(AppLocalizations l10n, GameType type) =>
    type == GameType.holdem ? l10n.holdem : l10n.omaha;

String stageLimitLabel(AppLocalizations l10n, Stage stage) {
  return switch (stage.limitType) {
    StageLimitType.none => l10n.noLimit,
    StageLimitType.hands => '${stage.limitValue ?? ''} ${l10n.hands}',
    StageLimitType.duration => '${stage.limitValue ?? ''} ${l10n.minutes}',
  };
}

String formatCountdown(Duration remaining) {
  final total = remaining.inSeconds;
  final minutes = (total ~/ 60).toString().padLeft(2, '0');
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
