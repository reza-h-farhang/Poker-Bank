/// User-facing appearance preferences stored locally.
final class AppSettings {
  const AppSettings({
    required this.language,
    required this.theme,
    this.onboardingDone = false,
  });

  static const AppSettings defaults = AppSettings(
    language: AppLanguage.system,
    theme: AppThemePreference.system,
  );

  final AppLanguage language;
  final AppThemePreference theme;
  final bool onboardingDone;

  AppSettings copyWith({
    AppLanguage? language,
    AppThemePreference? theme,
    bool? onboardingDone,
  }) {
    return AppSettings(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

enum AppLanguage {
  system('system'),
  english('en'),
  persian('fa');

  const AppLanguage(this.storageValue);

  final String storageValue;

  static AppLanguage fromStorage(String value) {
    for (final language in values) {
      if (language.storageValue == value) return language;
    }
    return AppLanguage.system;
  }
}

enum AppThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemePreference(this.storageValue);

  final String storageValue;

  static AppThemePreference fromStorage(String value) {
    for (final theme in values) {
      if (theme.storageValue == value) return theme;
    }
    return AppThemePreference.system;
  }
}
