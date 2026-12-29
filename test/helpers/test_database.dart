import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:poker_bank/core/database/app_database.dart';
import 'package:poker_bank/core/database/migrations/migration.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Directory> createTempDbDir() async {
  sqfliteFfiInit();
  return Directory.systemTemp.createTemp('poker_bank_test_');
}

Future<AppDatabase> openTestDatabase({
  required Directory directory,
  int? version,
  List<Migration>? migrations,
  DatabaseFactory? factory,
}) {
  return AppDatabase.open(
    factory: factory ?? databaseFactoryFfi,
    path: p.join(directory.path, 'poker_bank.db'),
    overrideVersion: version,
    overrideMigrations: migrations,
  );
}
