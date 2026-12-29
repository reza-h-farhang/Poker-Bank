// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Poker Bank';

  @override
  String get navHome => 'Home';

  @override
  String get navSessions => 'Sessions';

  @override
  String get navPlayers => 'Players';

  @override
  String get navSettings => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'Persian';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get currencyToman => 'toman';

  @override
  String get startupErrorTitle => 'Could not open local data';

  @override
  String get startupErrorBody =>
      'The local database could not be opened. Your previous data was not replaced.';

  @override
  String get onboardingTitle => 'Stored only on this device';

  @override
  String get onboardingBody =>
      'Poker Bank works offline. Export a backup regularly. Uninstalling the app can remove local data.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get homeEmpty => 'No active session.';

  @override
  String get newSession => 'New session';

  @override
  String get openSession => 'Open session';

  @override
  String get sessionsEmpty => 'No sessions yet.';

  @override
  String get playersEmpty => 'No players yet.';

  @override
  String get addPlayer => 'Add player';

  @override
  String get playerName => 'Player name';

  @override
  String get sessionTitle => 'Session title';

  @override
  String get buyInUnitLabel => 'Buy-in unit';

  @override
  String get feePercent => 'Fee percent';

  @override
  String get feeMin => 'Minimum fee';

  @override
  String get feeMax => 'Maximum fee';

  @override
  String get stopWhenFunded => 'Stop collecting when funded';

  @override
  String get allowPartialCashOut => 'Allow partial cash-out';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get startSession => 'Start session';

  @override
  String get markReview => 'Move to review';

  @override
  String get settleSession => 'Settle session';

  @override
  String get archiveSession => 'Archive session';

  @override
  String get reopenSession => 'Reopen session';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabPlayers => 'Players';

  @override
  String get tabExpenses => 'Expenses';

  @override
  String get tabStages => 'Stages';

  @override
  String get tabHistory => 'History';

  @override
  String get buyIn => 'Buy-in / top-up';

  @override
  String get cashOut => 'Cash-out';

  @override
  String get collectExpense => 'Collect expense';

  @override
  String get coverShortfall => 'Record coverage';

  @override
  String get allocateBox => 'Allocate box';

  @override
  String get amountLabel => 'Amount';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get noteLabel => 'Note';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusReview => 'Review';

  @override
  String get statusSettled => 'Settled';

  @override
  String get statusArchived => 'Archived';

  @override
  String get winner => 'Winner';

  @override
  String get loser => 'Loser';

  @override
  String get even => 'Even';

  @override
  String get invested => 'Invested';

  @override
  String get net => 'Net';

  @override
  String get target => 'Target';

  @override
  String get collected => 'Collected';

  @override
  String get remaining => 'Remaining';

  @override
  String get shortfall => 'Shortfall';

  @override
  String get reconciliation => 'Reconciliation';

  @override
  String get unexplained => 'Unexplained difference';

  @override
  String get settlementBlocked =>
      'Settlement is blocked until every difference is resolved.';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get importBackup => 'Restore backup';

  @override
  String get exportJson => 'Export JSON';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get backupExported => 'Backup saved.';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get confirmRestore => 'Restore replaces current local data. Continue?';

  @override
  String get addStage => 'Add stage';

  @override
  String get addBox => 'Add expense box';

  @override
  String get boxName => 'Box name';

  @override
  String get holdem => 'Texas Hold\'em';

  @override
  String get omaha => 'Omaha';

  @override
  String get duration => 'Duration';

  @override
  String get hands => 'Hands';

  @override
  String get noLimit => 'No limit';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get calculator => 'Fee calculator';

  @override
  String get referenceWin => 'Reference win amount';

  @override
  String get referenceFee => 'Reference fee';

  @override
  String get reverse => 'Reverse';

  @override
  String get schemaVersionLabel => 'Schema version';

  @override
  String get errorGeneric => 'The action could not be completed.';
}
