import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/app_widgets.dart';
import '../../../shared/ui.dart';
import '../domain/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final schema = ref.watch(appDatabaseProvider).readSchemaVersion();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppListCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(l10n.languageLabel, icon: Icons.language),
                SegmentedButton<AppLanguage>(
                  segments: [
                    ButtonSegment(
                      value: AppLanguage.system,
                      label: Text(l10n.languageSystem),
                    ),
                    ButtonSegment(
                      value: AppLanguage.english,
                      label: Text(l10n.languageEnglish),
                    ),
                    ButtonSegment(
                      value: AppLanguage.persian,
                      label: Text(l10n.languagePersian),
                    ),
                  ],
                  selected: {settings.language},
                  onSelectionChanged: (value) {
                    ref
                        .read(settingsProvider.notifier)
                        .setLanguage(value.single);
                  },
                ),
                const SizedBox(height: 16),
                SectionLabel(l10n.themeLabel, icon: Icons.contrast),
                SegmentedButton<AppThemePreference>(
                  segments: [
                    ButtonSegment(
                      value: AppThemePreference.system,
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment(
                      value: AppThemePreference.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment(
                      value: AppThemePreference.dark,
                      label: Text(l10n.themeDark),
                    ),
                  ],
                  selected: {settings.theme},
                  onSelectionChanged: (value) {
                    ref.read(settingsProvider.notifier).setTheme(value.single);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FutureBuilder<int>(
            future: schema,
            builder: (context, snapshot) =>
                Text('${l10n.schemaVersionLabel}: ${snapshot.data ?? '-'}'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _exportBackup(context, ref),
            child: Text(l10n.exportBackup),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _restoreBackup(context, ref),
            child: Text(l10n.importBackup),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = await ref.read(backupServiceProvider).exportTo(dir);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).backupExported)),
        );
      }
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.importBackup),
        content: Text(l10n.confirmRestore),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pbank'],
      );
      final path = picked?.path;
      if (path == null) return;
      final holder = ref.read(databaseHolderProvider);
      await holder.current.close();
      final support = await getApplicationSupportDirectory();
      await ref
          .read(backupServiceProvider)
          .restore(
            File(path),
            backupDirectory: Directory('${support.path}/pre-restore'),
          );
      await holder.reopen();
      ref.read(databaseGenerationProvider.notifier).bump();
      await ref.read(settingsProvider.notifier).load();
      invalidateBank(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.backupRestored)));
      }
    } catch (error) {
      try {
        await ref.read(databaseHolderProvider).reopen();
        ref.read(databaseGenerationProvider.notifier).bump();
      } catch (_) {}
      if (context.mounted) showError(context, error);
    }
  }
}
