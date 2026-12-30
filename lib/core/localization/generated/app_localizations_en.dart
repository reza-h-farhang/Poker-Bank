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

  @override
  String get editPlayer => 'Edit player';

  @override
  String get selectPlayers => 'Select players';

  @override
  String get selectPlayer => 'Select player';

  @override
  String get newPlayer => 'New player';

  @override
  String get boxOwner => 'Box owner';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get gameType => 'Game type';

  @override
  String get limitType => 'Limit type';

  @override
  String get stageValue => 'Limit value';

  @override
  String get minutes => 'Minutes';

  @override
  String get startStage => 'Start stage';

  @override
  String get stageRunning => 'Stage running';

  @override
  String get stageTimeUp => 'Stage time is up';

  @override
  String get stageTimeUpBody =>
      'The duration for this stage has ended. Mark it complete when play is finished.';

  @override
  String get remainingTime => 'Time left';

  @override
  String get nextStage => 'Next stage';

  @override
  String get finishGame => 'Finish game';

  @override
  String get playerSetup => 'Player setup';

  @override
  String get correctAmount => 'Correct amount';

  @override
  String get addTopUp => 'Add buy-in / top-up';

  @override
  String get removeFromSession => 'Remove from session';

  @override
  String get noStages => 'No stages yet.';

  @override
  String get assignWholeBox => 'Assign whole box';

  @override
  String get splitAmongPlayers => 'Split among players';

  @override
  String get quickAmounts => 'Quick amounts';

  @override
  String get currentStage => 'Current stage';

  @override
  String get stageNotStarted => 'Not started';

  @override
  String get editStage => 'Edit stage';

  @override
  String get removeStage => 'Remove stage';

  @override
  String get allStagesComplete => 'All stages are complete.';

  @override
  String get addExistingPlayer => 'Add existing player';

  @override
  String get noAvailablePlayers => 'No remaining player profiles.';

  @override
  String get createProfilesFirst =>
      'Add player profiles first, then select them for this session.';

  @override
  String get transactions => 'Transactions';

  @override
  String get tableResult => 'Table result';

  @override
  String fromBox(String box) {
    return 'From $box';
  }

  @override
  String get settlementNet => 'Settlement net';

  @override
  String get cashOutTotal => 'Cash-out';

  @override
  String get stageAlarmBody => 'Time is up for this stage.';

  @override
  String get hello => 'Hello';

  @override
  String get helloSubtitle => 'Manage your poker sessions easily';

  @override
  String get viewSession => 'View Session';

  @override
  String get recentSessions => 'Recent Sessions';

  @override
  String get seeAll => 'See All';

  @override
  String get activeSession => 'Active Session';

  @override
  String get totalPot => 'Total Pot';

  @override
  String get houseCollected => 'House Collected';

  @override
  String get startedAt => 'Started';

  @override
  String get sessionInfo => 'Session Info';

  @override
  String minimumBuyIn(String amount) {
    return 'Minimum buy-in: $amount';
  }

  @override
  String get gameStructure => 'Game Structure';

  @override
  String get expenseBoxes => 'Expense Boxes';

  @override
  String get edit => 'Edit';

  @override
  String get createSession => 'Create Session';

  @override
  String get tabActivity => 'Activity';

  @override
  String get topUp => 'Top-Up';

  @override
  String get collectExpenses => 'Collect Expenses';

  @override
  String get totalTarget => 'Total Target';

  @override
  String get registerCollection => 'Register New Collection';

  @override
  String get enterReceivedAmount => 'Enter the received amount';

  @override
  String get add => 'Add';

  @override
  String get settlement => 'Settlement';

  @override
  String get playerCashOuts => 'Player Cash-Outs';

  @override
  String get expenseAllocation => 'Expense Allocation';

  @override
  String get balancesBalanced => 'All balances are balanced!';

  @override
  String balancesTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get finalizeSettlement => 'Finalize Settlement';

  @override
  String get sessionDetails => 'Session Details';

  @override
  String get activityTimeline => 'Activity Timeline';

  @override
  String get exportReport => 'Export Report';

  @override
  String get totalBuyIns => 'Total Buy-ins';

  @override
  String get expenses => 'Expenses';

  @override
  String get netResult => 'Net Result';

  @override
  String get sessionStarted => 'Session started';

  @override
  String get sessionSettledEvent => 'Session settled';

  @override
  String get sessionCreatedEvent => 'Session created';

  @override
  String playerJoined(String name, String amount) {
    return '$name joined ($amount)';
  }

  @override
  String playerToppedUp(String name, String amount) {
    return '$name topped up ($amount)';
  }

  @override
  String playerCashedOut(String name, String amount) {
    return '$name cashed out ($amount)';
  }

  @override
  String collectedExpensesEvent(String amount) {
    return 'Collected $amount (Expenses)';
  }

  @override
  String coverageEvent(String amount) {
    return 'Coverage $amount';
  }

  @override
  String get collectionPolicy => 'Collection policy';

  @override
  String get selectBox => 'Select an expense box';

  @override
  String get editTarget => 'Edit target';

  @override
  String get coverage => 'Coverage';

  @override
  String get funded => 'Funded';

  @override
  String get playersMissingCashOut =>
      'Cash-out is missing for one or more players.';

  @override
  String get tableResidual => 'Table residual';

  @override
  String get unallocated => 'Unallocated';

  @override
  String get reviewSession => 'Review session';

  @override
  String get openMenu => 'Session actions';

  @override
  String endsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get noActiveSession => 'No active session.';

  @override
  String get selectPlayerFirst => 'Select a player first.';

  @override
  String get overrideCollection =>
      'Amount exceeds the remaining target. Confirm override?';

  @override
  String allocationPercents(String names) {
    return '$names';
  }
}
