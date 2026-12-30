// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'بانک پوکر';

  @override
  String get navHome => 'خانه';

  @override
  String get navSessions => 'نشست‌ها';

  @override
  String get navPlayers => 'بازیکنان';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get languageLabel => 'زبان';

  @override
  String get languageSystem => 'سیستم';

  @override
  String get languageEnglish => 'انگلیسی';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get themeLabel => 'پوسته';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get currencyToman => 'تومان';

  @override
  String get startupErrorTitle => 'داده‌های محلی باز نشد';

  @override
  String get startupErrorBody =>
      'پایگاه داده محلی باز نشد. داده‌های قبلی جایگزین نشده‌اند.';

  @override
  String get onboardingTitle => 'فقط روی همین دستگاه ذخیره می‌شود';

  @override
  String get onboardingBody =>
      'بانک پوکر بدون اینترنت کار می‌کند. مرتب پشتیبان بگیرید. حذف برنامه ممکن است داده‌های محلی را پاک کند.';

  @override
  String get onboardingContinue => 'ادامه';

  @override
  String get homeEmpty => 'نشست فعالی وجود ندارد.';

  @override
  String get newSession => 'نشست جدید';

  @override
  String get openSession => 'باز کردن نشست';

  @override
  String get sessionsEmpty => 'هنوز نشستی ثبت نشده است.';

  @override
  String get playersEmpty => 'هنوز بازیکنی ثبت نشده است.';

  @override
  String get addPlayer => 'افزودن بازیکن';

  @override
  String get playerName => 'نام بازیکن';

  @override
  String get sessionTitle => 'عنوان نشست';

  @override
  String get buyInUnitLabel => 'واحد بای‌این';

  @override
  String get feePercent => 'درصد کارمزد';

  @override
  String get feeMin => 'حداقل کارمزد';

  @override
  String get feeMax => 'حداکثر کارمزد';

  @override
  String get stopWhenFunded => 'توقف دریافت پس از تأمین کامل';

  @override
  String get allowPartialCashOut => 'اجازه تسویه جزئی';

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'انصراف';

  @override
  String get startSession => 'شروع نشست';

  @override
  String get markReview => 'رفتن به بازبینی';

  @override
  String get settleSession => 'تسویه نشست';

  @override
  String get archiveSession => 'بایگانی نشست';

  @override
  String get reopenSession => 'بازگشایی نشست';

  @override
  String get tabOverview => 'نمای کلی';

  @override
  String get tabPlayers => 'بازیکنان';

  @override
  String get tabExpenses => 'هزینه‌ها';

  @override
  String get tabStages => 'مراحل';

  @override
  String get tabHistory => 'تاریخچه';

  @override
  String get buyIn => 'بای‌این / افزایش';

  @override
  String get cashOut => 'تسویه';

  @override
  String get collectExpense => 'دریافت هزینه';

  @override
  String get coverShortfall => 'ثبت پوشش کسری';

  @override
  String get allocateBox => 'تخصیص صندوق';

  @override
  String get amountLabel => 'مبلغ';

  @override
  String get reasonLabel => 'دلیل';

  @override
  String get noteLabel => 'یادداشت';

  @override
  String get statusDraft => 'پیش‌نویس';

  @override
  String get statusRunning => 'در حال اجرا';

  @override
  String get statusReview => 'بازبینی';

  @override
  String get statusSettled => 'تسویه‌شده';

  @override
  String get statusArchived => 'بایگانی';

  @override
  String get winner => 'برنده';

  @override
  String get loser => 'بازنده';

  @override
  String get even => 'کیت';

  @override
  String get invested => 'سرمایه';

  @override
  String get net => 'خالص';

  @override
  String get target => 'هدف';

  @override
  String get collected => 'دریافت‌شده';

  @override
  String get remaining => 'باقی‌مانده';

  @override
  String get shortfall => 'کسری';

  @override
  String get reconciliation => 'مغایرت‌گیری';

  @override
  String get unexplained => 'اختلاف توضیح‌داده‌نشده';

  @override
  String get settlementBlocked => 'تا رفع همه اختلاف‌ها تسویه مسدود است.';

  @override
  String get exportBackup => 'خروجی پشتیبان';

  @override
  String get importBackup => 'بازیابی پشتیبان';

  @override
  String get exportJson => 'خروجی JSON';

  @override
  String get exportCsv => 'خروجی CSV';

  @override
  String get exportPdf => 'خروجی PDF';

  @override
  String get backupExported => 'پشتیبان ذخیره شد.';

  @override
  String get backupRestored => 'پشتیبان بازیابی شد.';

  @override
  String get confirmRestore =>
      'بازیابی داده‌های فعلی را جایگزین می‌کند. ادامه می‌دهید؟';

  @override
  String get addStage => 'افزودن مرحله';

  @override
  String get addBox => 'افزودن صندوق هزینه';

  @override
  String get boxName => 'نام صندوق';

  @override
  String get holdem => 'تگزاس هولدم';

  @override
  String get omaha => 'اوماها';

  @override
  String get duration => 'مدت';

  @override
  String get hands => 'دست';

  @override
  String get noLimit => 'بدون محدودیت';

  @override
  String get markComplete => 'علامت اتمام';

  @override
  String get calculator => 'ماشین‌حساب کارمزد';

  @override
  String get referenceWin => 'مبلغ برد مرجع';

  @override
  String get referenceFee => 'کارمزد مرجع';

  @override
  String get reverse => 'برگشت';

  @override
  String get schemaVersionLabel => 'نسخه طرح پایگاه داده';

  @override
  String get errorGeneric => 'انجام این کار ممکن نشد.';

  @override
  String get editPlayer => 'ویرایش بازیکن';

  @override
  String get selectPlayers => 'انتخاب بازیکنان';

  @override
  String get selectPlayer => 'انتخاب بازیکن';

  @override
  String get newPlayer => 'بازیکن جدید';

  @override
  String get boxOwner => 'مالک صندوق';

  @override
  String get unassigned => 'تعیین‌نشده';

  @override
  String get gameType => 'نوع بازی';

  @override
  String get limitType => 'نوع محدودیت';

  @override
  String get stageValue => 'مقدار محدودیت';

  @override
  String get minutes => 'دقیقه';

  @override
  String get startStage => 'شروع مرحله';

  @override
  String get stageRunning => 'مرحله در حال اجرا';

  @override
  String get stageTimeUp => 'زمان مرحله تمام شد';

  @override
  String get stageTimeUpBody =>
      'مدت این مرحله به پایان رسید. پس از اتمام بازی، آن را کامل علامت بزنید.';

  @override
  String get remainingTime => 'زمان باقی‌مانده';

  @override
  String get nextStage => 'مرحله بعد';

  @override
  String get finishGame => 'پایان بازی';

  @override
  String get playerSetup => 'تنظیم بازیکن';

  @override
  String get correctAmount => 'اصلاح مبلغ';

  @override
  String get addTopUp => 'افزودن بای‌این / افزایش';

  @override
  String get removeFromSession => 'حذف از نشست';

  @override
  String get noStages => 'هنوز مرحله‌ای ثبت نشده است.';

  @override
  String get assignWholeBox => 'تخصیص کل صندوق';

  @override
  String get splitAmongPlayers => 'تقسیم بین بازیکنان';

  @override
  String get quickAmounts => 'مبالغ سریع';

  @override
  String get currentStage => 'مرحله فعلی';

  @override
  String get stageNotStarted => 'شروع نشده';

  @override
  String get editStage => 'ویرایش مرحله';

  @override
  String get removeStage => 'حذف مرحله';

  @override
  String get allStagesComplete => 'همه مراحل تمام شده‌اند.';

  @override
  String get addExistingPlayer => 'افزودن بازیکن موجود';

  @override
  String get noAvailablePlayers => 'پروفایل بازیکن باقی‌مانده‌ای نیست.';

  @override
  String get createProfilesFirst =>
      'ابتدا پروفایل بازیکن بسازید، بعد آن‌ها را برای این نشست انتخاب کنید.';

  @override
  String get transactions => 'تراکنش‌ها';

  @override
  String get tableResult => 'نتیجه میز';

  @override
  String fromBox(String box) {
    return 'از صندوق $box';
  }

  @override
  String get settlementNet => 'خالص تسویه';

  @override
  String get cashOutTotal => 'تسویه';

  @override
  String get stageAlarmBody => 'زمان این مرحله تمام شد.';

  @override
  String get hello => 'سلام';

  @override
  String get helloSubtitle => 'نشست‌های پوکر را به‌سادگی مدیریت کنید';

  @override
  String get viewSession => 'مشاهده نشست';

  @override
  String get recentSessions => 'نشست‌های اخیر';

  @override
  String get seeAll => 'همه';

  @override
  String get activeSession => 'نشست فعال';

  @override
  String get totalPot => 'مجموع میز';

  @override
  String get houseCollected => 'دریافت خانه';

  @override
  String get startedAt => 'شروع';

  @override
  String get sessionInfo => 'اطلاعات نشست';

  @override
  String minimumBuyIn(String amount) {
    return 'حداقل بای‌این: $amount';
  }

  @override
  String get gameStructure => 'ساختار بازی';

  @override
  String get expenseBoxes => 'صندوق‌های هزینه';

  @override
  String get edit => 'ویرایش';

  @override
  String get createSession => 'ایجاد نشست';

  @override
  String get tabActivity => 'فعالیت';

  @override
  String get topUp => 'افزایش';

  @override
  String get collectExpenses => 'دریافت هزینه‌ها';

  @override
  String get totalTarget => 'هدف کل';

  @override
  String get registerCollection => 'ثبت دریافت جدید';

  @override
  String get enterReceivedAmount => 'مبلغ دریافت‌شده را وارد کنید';

  @override
  String get add => 'افزودن';

  @override
  String get settlement => 'تسویه';

  @override
  String get playerCashOuts => 'تسویه بازیکنان';

  @override
  String get expenseAllocation => 'تخصیص هزینه';

  @override
  String get balancesBalanced => 'همه مانده‌ها تراز هستند!';

  @override
  String balancesTotal(String amount) {
    return 'جمع: $amount';
  }

  @override
  String get finalizeSettlement => 'نهایی کردن تسویه';

  @override
  String get sessionDetails => 'جزئیات نشست';

  @override
  String get activityTimeline => 'خط زمانی فعالیت';

  @override
  String get exportReport => 'خروجی گزارش';

  @override
  String get totalBuyIns => 'مجموع بای‌این';

  @override
  String get expenses => 'هزینه‌ها';

  @override
  String get netResult => 'نتیجه خالص';

  @override
  String get sessionStarted => 'نشست شروع شد';

  @override
  String get sessionSettledEvent => 'نشست تسویه شد';

  @override
  String get sessionCreatedEvent => 'نشست ایجاد شد';

  @override
  String playerJoined(String name, String amount) {
    return '$name پیوست ($amount)';
  }

  @override
  String playerToppedUp(String name, String amount) {
    return '$name افزایش داد ($amount)';
  }

  @override
  String playerCashedOut(String name, String amount) {
    return '$name تسویه کرد ($amount)';
  }

  @override
  String collectedExpensesEvent(String amount) {
    return 'دریافت $amount (هزینه‌ها)';
  }

  @override
  String coverageEvent(String amount) {
    return 'پوشش $amount';
  }

  @override
  String get collectionPolicy => 'سیاست دریافت';

  @override
  String get selectBox => 'یک صندوق هزینه انتخاب کنید';

  @override
  String get editTarget => 'ویرایش هدف';

  @override
  String get coverage => 'پوشش';

  @override
  String get funded => 'تأمین‌شده';

  @override
  String get playersMissingCashOut => 'تسویه یک یا چند بازیکن ثبت نشده است.';

  @override
  String get tableResidual => 'مانده میز';

  @override
  String get unallocated => 'تخصیص‌نشده';

  @override
  String get reviewSession => 'بازبینی نشست';

  @override
  String get openMenu => 'اقدام‌های نشست';

  @override
  String endsAt(String time) {
    return 'پایان در $time';
  }

  @override
  String get noActiveSession => 'نشست فعالی وجود ندارد.';

  @override
  String get selectPlayerFirst => 'ابتدا یک بازیکن انتخاب کنید.';

  @override
  String get overrideCollection =>
      'مبلغ از باقی‌مانده هدف بیشتر است. عبور را تأیید می‌کنید؟';

  @override
  String allocationPercents(String names) {
    return '$names';
  }
}
