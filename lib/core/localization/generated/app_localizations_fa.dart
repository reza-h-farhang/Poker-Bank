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
}
