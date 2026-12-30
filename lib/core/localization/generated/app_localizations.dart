import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Poker Bank'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get navSessions;

  /// No description provided for @navPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get navPlayers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get languagePersian;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @currencyToman.
  ///
  /// In en, this message translates to:
  /// **'toman'**
  String get currencyToman;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not open local data'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The local database could not be opened. Your previous data was not replaced.'**
  String get startupErrorBody;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this device'**
  String get onboardingTitle;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Poker Bank works offline. Export a backup regularly. Uninstalling the app can remove local data.'**
  String get onboardingBody;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active session.'**
  String get homeEmpty;

  /// No description provided for @newSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get newSession;

  /// No description provided for @openSession.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get openSession;

  /// No description provided for @sessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get sessionsEmpty;

  /// No description provided for @playersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No players yet.'**
  String get playersEmpty;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayer;

  /// No description provided for @playerName.
  ///
  /// In en, this message translates to:
  /// **'Player name'**
  String get playerName;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session title'**
  String get sessionTitle;

  /// No description provided for @buyInUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy-in unit'**
  String get buyInUnitLabel;

  /// No description provided for @feePercent.
  ///
  /// In en, this message translates to:
  /// **'Fee percent'**
  String get feePercent;

  /// No description provided for @feeMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum fee'**
  String get feeMin;

  /// No description provided for @feeMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum fee'**
  String get feeMax;

  /// No description provided for @stopWhenFunded.
  ///
  /// In en, this message translates to:
  /// **'Stop collecting when funded'**
  String get stopWhenFunded;

  /// No description provided for @allowPartialCashOut.
  ///
  /// In en, this message translates to:
  /// **'Allow partial cash-out'**
  String get allowPartialCashOut;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @startSession.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get startSession;

  /// No description provided for @markReview.
  ///
  /// In en, this message translates to:
  /// **'Move to review'**
  String get markReview;

  /// No description provided for @settleSession.
  ///
  /// In en, this message translates to:
  /// **'Settle session'**
  String get settleSession;

  /// No description provided for @archiveSession.
  ///
  /// In en, this message translates to:
  /// **'Archive session'**
  String get archiveSession;

  /// No description provided for @reopenSession.
  ///
  /// In en, this message translates to:
  /// **'Reopen session'**
  String get reopenSession;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get tabPlayers;

  /// No description provided for @tabExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tabExpenses;

  /// No description provided for @tabStages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get tabStages;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @buyIn.
  ///
  /// In en, this message translates to:
  /// **'Buy-in / top-up'**
  String get buyIn;

  /// No description provided for @cashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash-out'**
  String get cashOut;

  /// No description provided for @collectExpense.
  ///
  /// In en, this message translates to:
  /// **'Collect expense'**
  String get collectExpense;

  /// No description provided for @coverShortfall.
  ///
  /// In en, this message translates to:
  /// **'Record coverage'**
  String get coverShortfall;

  /// No description provided for @allocateBox.
  ///
  /// In en, this message translates to:
  /// **'Allocate box'**
  String get allocateBox;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get statusRunning;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get statusReview;

  /// No description provided for @statusSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get statusSettled;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @winner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winner;

  /// No description provided for @loser.
  ///
  /// In en, this message translates to:
  /// **'Loser'**
  String get loser;

  /// No description provided for @even.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get even;

  /// No description provided for @invested.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get invested;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @shortfall.
  ///
  /// In en, this message translates to:
  /// **'Shortfall'**
  String get shortfall;

  /// No description provided for @reconciliation.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation'**
  String get reconciliation;

  /// No description provided for @unexplained.
  ///
  /// In en, this message translates to:
  /// **'Unexplained difference'**
  String get unexplained;

  /// No description provided for @settlementBlocked.
  ///
  /// In en, this message translates to:
  /// **'Settlement is blocked until every difference is resolved.'**
  String get settlementBlocked;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get importBackup;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportJson;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupExported;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @confirmRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore replaces current local data. Continue?'**
  String get confirmRestore;

  /// No description provided for @addStage.
  ///
  /// In en, this message translates to:
  /// **'Add stage'**
  String get addStage;

  /// No description provided for @addBox.
  ///
  /// In en, this message translates to:
  /// **'Add expense box'**
  String get addBox;

  /// No description provided for @boxName.
  ///
  /// In en, this message translates to:
  /// **'Box name'**
  String get boxName;

  /// No description provided for @holdem.
  ///
  /// In en, this message translates to:
  /// **'Texas Hold\'em'**
  String get holdem;

  /// No description provided for @omaha.
  ///
  /// In en, this message translates to:
  /// **'Omaha'**
  String get omaha;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @hands.
  ///
  /// In en, this message translates to:
  /// **'Hands'**
  String get hands;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @calculator.
  ///
  /// In en, this message translates to:
  /// **'Fee calculator'**
  String get calculator;

  /// No description provided for @referenceWin.
  ///
  /// In en, this message translates to:
  /// **'Reference win amount'**
  String get referenceWin;

  /// No description provided for @referenceFee.
  ///
  /// In en, this message translates to:
  /// **'Reference fee'**
  String get referenceFee;

  /// No description provided for @reverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get reverse;

  /// No description provided for @schemaVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Schema version'**
  String get schemaVersionLabel;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed.'**
  String get errorGeneric;

  /// No description provided for @editPlayer.
  ///
  /// In en, this message translates to:
  /// **'Edit player'**
  String get editPlayer;

  /// No description provided for @selectPlayers.
  ///
  /// In en, this message translates to:
  /// **'Select players'**
  String get selectPlayers;

  /// No description provided for @selectPlayer.
  ///
  /// In en, this message translates to:
  /// **'Select player'**
  String get selectPlayer;

  /// No description provided for @newPlayer.
  ///
  /// In en, this message translates to:
  /// **'New player'**
  String get newPlayer;

  /// No description provided for @boxOwner.
  ///
  /// In en, this message translates to:
  /// **'Box owner'**
  String get boxOwner;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @gameType.
  ///
  /// In en, this message translates to:
  /// **'Game type'**
  String get gameType;

  /// No description provided for @limitType.
  ///
  /// In en, this message translates to:
  /// **'Limit type'**
  String get limitType;

  /// No description provided for @stageValue.
  ///
  /// In en, this message translates to:
  /// **'Limit value'**
  String get stageValue;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @startStage.
  ///
  /// In en, this message translates to:
  /// **'Start stage'**
  String get startStage;

  /// No description provided for @stageRunning.
  ///
  /// In en, this message translates to:
  /// **'Stage running'**
  String get stageRunning;

  /// No description provided for @stageTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Stage time is up'**
  String get stageTimeUp;

  /// No description provided for @stageTimeUpBody.
  ///
  /// In en, this message translates to:
  /// **'The duration for this stage has ended. Mark it complete when play is finished.'**
  String get stageTimeUpBody;

  /// No description provided for @remainingTime.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get remainingTime;

  /// No description provided for @nextStage.
  ///
  /// In en, this message translates to:
  /// **'Next stage'**
  String get nextStage;

  /// No description provided for @finishGame.
  ///
  /// In en, this message translates to:
  /// **'Finish game'**
  String get finishGame;

  /// No description provided for @playerSetup.
  ///
  /// In en, this message translates to:
  /// **'Player setup'**
  String get playerSetup;

  /// No description provided for @correctAmount.
  ///
  /// In en, this message translates to:
  /// **'Correct amount'**
  String get correctAmount;

  /// No description provided for @addTopUp.
  ///
  /// In en, this message translates to:
  /// **'Add buy-in / top-up'**
  String get addTopUp;

  /// No description provided for @removeFromSession.
  ///
  /// In en, this message translates to:
  /// **'Remove from session'**
  String get removeFromSession;

  /// No description provided for @noStages.
  ///
  /// In en, this message translates to:
  /// **'No stages yet.'**
  String get noStages;

  /// No description provided for @assignWholeBox.
  ///
  /// In en, this message translates to:
  /// **'Assign whole box'**
  String get assignWholeBox;

  /// No description provided for @splitAmongPlayers.
  ///
  /// In en, this message translates to:
  /// **'Split among players'**
  String get splitAmongPlayers;

  /// No description provided for @quickAmounts.
  ///
  /// In en, this message translates to:
  /// **'Quick amounts'**
  String get quickAmounts;

  /// No description provided for @currentStage.
  ///
  /// In en, this message translates to:
  /// **'Current stage'**
  String get currentStage;

  /// No description provided for @stageNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get stageNotStarted;

  /// No description provided for @editStage.
  ///
  /// In en, this message translates to:
  /// **'Edit stage'**
  String get editStage;

  /// No description provided for @removeStage.
  ///
  /// In en, this message translates to:
  /// **'Remove stage'**
  String get removeStage;

  /// No description provided for @allStagesComplete.
  ///
  /// In en, this message translates to:
  /// **'All stages are complete.'**
  String get allStagesComplete;

  /// No description provided for @addExistingPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add existing player'**
  String get addExistingPlayer;

  /// No description provided for @noAvailablePlayers.
  ///
  /// In en, this message translates to:
  /// **'No remaining player profiles.'**
  String get noAvailablePlayers;

  /// No description provided for @createProfilesFirst.
  ///
  /// In en, this message translates to:
  /// **'Add player profiles first, then select them for this session.'**
  String get createProfilesFirst;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @tableResult.
  ///
  /// In en, this message translates to:
  /// **'Table result'**
  String get tableResult;

  /// No description provided for @fromBox.
  ///
  /// In en, this message translates to:
  /// **'From {box}'**
  String fromBox(String box);

  /// No description provided for @settlementNet.
  ///
  /// In en, this message translates to:
  /// **'Settlement net'**
  String get settlementNet;

  /// No description provided for @cashOutTotal.
  ///
  /// In en, this message translates to:
  /// **'Cash-out'**
  String get cashOutTotal;

  /// No description provided for @stageAlarmBody.
  ///
  /// In en, this message translates to:
  /// **'Time is up for this stage.'**
  String get stageAlarmBody;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @helloSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your poker sessions easily'**
  String get helloSubtitle;

  /// No description provided for @viewSession.
  ///
  /// In en, this message translates to:
  /// **'View Session'**
  String get viewSession;

  /// No description provided for @recentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent Sessions'**
  String get recentSessions;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @activeSession.
  ///
  /// In en, this message translates to:
  /// **'Active Session'**
  String get activeSession;

  /// No description provided for @totalPot.
  ///
  /// In en, this message translates to:
  /// **'Total Pot'**
  String get totalPot;

  /// No description provided for @houseCollected.
  ///
  /// In en, this message translates to:
  /// **'House Collected'**
  String get houseCollected;

  /// No description provided for @startedAt.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get startedAt;

  /// No description provided for @sessionInfo.
  ///
  /// In en, this message translates to:
  /// **'Session Info'**
  String get sessionInfo;

  /// No description provided for @minimumBuyIn.
  ///
  /// In en, this message translates to:
  /// **'Minimum buy-in: {amount}'**
  String minimumBuyIn(String amount);

  /// No description provided for @gameStructure.
  ///
  /// In en, this message translates to:
  /// **'Game Structure'**
  String get gameStructure;

  /// No description provided for @expenseBoxes.
  ///
  /// In en, this message translates to:
  /// **'Expense Boxes'**
  String get expenseBoxes;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @createSession.
  ///
  /// In en, this message translates to:
  /// **'Create Session'**
  String get createSession;

  /// No description provided for @tabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get tabActivity;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top-Up'**
  String get topUp;

  /// No description provided for @collectExpenses.
  ///
  /// In en, this message translates to:
  /// **'Collect Expenses'**
  String get collectExpenses;

  /// No description provided for @totalTarget.
  ///
  /// In en, this message translates to:
  /// **'Total Target'**
  String get totalTarget;

  /// No description provided for @registerCollection.
  ///
  /// In en, this message translates to:
  /// **'Register New Collection'**
  String get registerCollection;

  /// No description provided for @enterReceivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the received amount'**
  String get enterReceivedAmount;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @settlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get settlement;

  /// No description provided for @playerCashOuts.
  ///
  /// In en, this message translates to:
  /// **'Player Cash-Outs'**
  String get playerCashOuts;

  /// No description provided for @expenseAllocation.
  ///
  /// In en, this message translates to:
  /// **'Expense Allocation'**
  String get expenseAllocation;

  /// No description provided for @balancesBalanced.
  ///
  /// In en, this message translates to:
  /// **'All balances are balanced!'**
  String get balancesBalanced;

  /// No description provided for @balancesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String balancesTotal(String amount);

  /// No description provided for @finalizeSettlement.
  ///
  /// In en, this message translates to:
  /// **'Finalize Settlement'**
  String get finalizeSettlement;

  /// No description provided for @sessionDetails.
  ///
  /// In en, this message translates to:
  /// **'Session Details'**
  String get sessionDetails;

  /// No description provided for @activityTimeline.
  ///
  /// In en, this message translates to:
  /// **'Activity Timeline'**
  String get activityTimeline;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export Report'**
  String get exportReport;

  /// No description provided for @totalBuyIns.
  ///
  /// In en, this message translates to:
  /// **'Total Buy-ins'**
  String get totalBuyIns;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @netResult.
  ///
  /// In en, this message translates to:
  /// **'Net Result'**
  String get netResult;

  /// No description provided for @sessionStarted.
  ///
  /// In en, this message translates to:
  /// **'Session started'**
  String get sessionStarted;

  /// No description provided for @sessionSettledEvent.
  ///
  /// In en, this message translates to:
  /// **'Session settled'**
  String get sessionSettledEvent;

  /// No description provided for @sessionCreatedEvent.
  ///
  /// In en, this message translates to:
  /// **'Session created'**
  String get sessionCreatedEvent;

  /// No description provided for @playerJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined ({amount})'**
  String playerJoined(String name, String amount);

  /// No description provided for @playerToppedUp.
  ///
  /// In en, this message translates to:
  /// **'{name} topped up ({amount})'**
  String playerToppedUp(String name, String amount);

  /// No description provided for @playerCashedOut.
  ///
  /// In en, this message translates to:
  /// **'{name} cashed out ({amount})'**
  String playerCashedOut(String name, String amount);

  /// No description provided for @collectedExpensesEvent.
  ///
  /// In en, this message translates to:
  /// **'Collected {amount} (Expenses)'**
  String collectedExpensesEvent(String amount);

  /// No description provided for @coverageEvent.
  ///
  /// In en, this message translates to:
  /// **'Coverage {amount}'**
  String coverageEvent(String amount);

  /// No description provided for @collectionPolicy.
  ///
  /// In en, this message translates to:
  /// **'Collection policy'**
  String get collectionPolicy;

  /// No description provided for @selectBox.
  ///
  /// In en, this message translates to:
  /// **'Select an expense box'**
  String get selectBox;

  /// No description provided for @editTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit target'**
  String get editTarget;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @funded.
  ///
  /// In en, this message translates to:
  /// **'Funded'**
  String get funded;

  /// No description provided for @playersMissingCashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash-out is missing for one or more players.'**
  String get playersMissingCashOut;

  /// No description provided for @tableResidual.
  ///
  /// In en, this message translates to:
  /// **'Table residual'**
  String get tableResidual;

  /// No description provided for @unallocated.
  ///
  /// In en, this message translates to:
  /// **'Unallocated'**
  String get unallocated;

  /// No description provided for @reviewSession.
  ///
  /// In en, this message translates to:
  /// **'Review session'**
  String get reviewSession;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Session actions'**
  String get openMenu;

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String endsAt(String time);

  /// No description provided for @noActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active session.'**
  String get noActiveSession;

  /// No description provided for @selectPlayerFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a player first.'**
  String get selectPlayerFirst;

  /// No description provided for @overrideCollection.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds the remaining target. Confirm override?'**
  String get overrideCollection;

  /// No description provided for @allocationPercents.
  ///
  /// In en, this message translates to:
  /// **'{names}'**
  String allocationPercents(String names);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
