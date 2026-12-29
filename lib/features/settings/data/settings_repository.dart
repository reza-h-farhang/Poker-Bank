import '../domain/app_settings.dart';

/// Persistence boundary for local appearance settings.
abstract interface class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
