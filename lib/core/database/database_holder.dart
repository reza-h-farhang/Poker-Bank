import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app_database.dart';

/// Mutable owner of the live database connection so restore can reopen it.
final class DatabaseHolder {
  DatabaseHolder(this.current);

  AppDatabase current;

  Future<void> reopen() async {
    final path = current.path;
    try {
      await current.close();
    } catch (_) {}
    current = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
  }
}
