import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/backup/backup_service.dart';
import '../core/backup/export_service.dart';
import '../core/database/app_database.dart';
import '../core/database/database_holder.dart';
import '../core/database/schema.dart';
import '../features/players/domain/player.dart';
import '../features/sessions/application/bank_service.dart';
import '../features/sessions/domain/poker_session.dart';
import '../features/sessions/domain/session_snapshot.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/data/sqlite_settings_repository.dart';
import '../features/settings/domain/app_settings.dart';

final databaseHolderProvider = Provider<DatabaseHolder>((ref) {
  throw StateError('DatabaseHolder must be overridden during bootstrap');
});

final databaseGenerationProvider = NotifierProvider<DatabaseGeneration, int>(
  DatabaseGeneration.new,
);

class DatabaseGeneration extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  ref.watch(databaseGenerationProvider);
  return ref.watch(databaseHolderProvider).current;
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SqliteSettingsRepository(ref.watch(appDatabaseProvider).database);
});

final bankServiceProvider = Provider<BankService>((ref) {
  return BankService(ref.watch(appDatabaseProvider));
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    databasePath: ref.watch(appDatabaseProvider).path,
    schemaVersion: currentSchemaVersion,
  );
});

final exportServiceProvider = Provider<ExportService>((ref) => ExportService());

final sessionsProvider = FutureProvider<List<PokerSession>>((ref) {
  return ref.watch(bankServiceProvider).listSessions();
});

final playersProvider = FutureProvider<List<Player>>((ref) {
  return ref.watch(bankServiceProvider).listPlayers();
});

final sessionSnapshotProvider = FutureProvider.family<SessionSnapshot, String>((
  ref,
  sessionId,
) {
  return ref.watch(bankServiceProvider).load(sessionId);
});

final sessionSnapshotsProvider = FutureProvider<List<SessionSnapshot>>((
  ref,
) async {
  final sessions = await ref.watch(sessionsProvider.future);
  final bank = ref.watch(bankServiceProvider);
  return [for (final session in sessions) await bank.load(session.id)];
});

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => AppSettings.defaults;

  Future<void> load() async {
    state = await ref.read(settingsRepositoryProvider).load();
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _save(state.copyWith(language: language));
  }

  Future<void> setTheme(AppThemePreference theme) async {
    await _save(state.copyWith(theme: theme));
  }

  Future<void> completeOnboarding() async {
    await _save(state.copyWith(onboardingDone: true));
  }

  Future<void> _save(AppSettings next) async {
    await ref.read(settingsRepositoryProvider).save(next);
    state = next;
  }
}

Locale? localeFor(AppLanguage language) => switch (language) {
  AppLanguage.system => null,
  AppLanguage.english => const Locale('en'),
  AppLanguage.persian => const Locale('fa'),
};

ThemeMode themeModeFor(AppThemePreference theme) => switch (theme) {
  AppThemePreference.system => ThemeMode.system,
  AppThemePreference.light => ThemeMode.light,
  AppThemePreference.dark => ThemeMode.dark,
};

void initializeSqlite() {
  sqfliteFfiInit();
}

void invalidateBank(WidgetRef ref, [String? sessionId]) {
  ref.invalidate(sessionsProvider);
  ref.invalidate(playersProvider);
  ref.invalidate(sessionSnapshotsProvider);
  ref.invalidate(sessionSnapshotProvider);
}
