import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/database/app_database.dart';
import '../core/database/database_holder.dart';
import '../core/database/database_paths.dart';
import '../core/notifications/stage_alarm.dart';
import 'poker_bank_app.dart';
import 'providers.dart';

/// Opens local storage and starts the application.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeSqlite();
  await StageAlarm.instance.initialize();
  try {
    final path = await resolvePokerBankDatabasePath();
    final database = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    final holder = DatabaseHolder(database);
    final container = ProviderContainer(
      overrides: [databaseHolderProvider.overrideWithValue(holder)],
    );
    await container.read(settingsProvider.notifier).load();
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const PokerBankApp(),
      ),
    );
  } catch (error) {
    runApp(StartupErrorApp(message: error.toString()));
  }
}
