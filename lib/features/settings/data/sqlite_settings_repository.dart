import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../domain/app_settings.dart';
import 'settings_repository.dart';

/// SQLite implementation of [SettingsRepository].
final class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._db);

  final Database _db;

  @override
  Future<AppSettings> load() async {
    final rows = await _db.query('app_settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return AppSettings.defaults;
    final row = rows.single;
    return AppSettings(
      language: AppLanguage.fromStorage(row['language_code']! as String),
      theme: AppThemePreference.fromStorage(row['theme_mode']! as String),
      onboardingDone: (row['onboarding_done'] as int? ?? 0) == 1,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _db.insert('app_settings', {
      'id': 1,
      'language_code': settings.language.storageValue,
      'theme_mode': settings.theme.storageValue,
      'onboarding_done': settings.onboardingDone ? 1 : 0,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
