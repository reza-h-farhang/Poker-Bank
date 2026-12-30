import 'migrations/migration.dart';
import 'migrations/migration_v1_initial_schema.dart';
import 'migrations/migration_v2_session_notes.dart';
import 'migrations/migration_v3_accounting_schema.dart';
import 'migrations/migration_v4_stage_timer_box_owner.dart';

/// Current SQLite schema version. Bump only when adding a [Migration].
const int currentSchemaVersion = 4;

/// Ordered, contiguous migration chain ending at [currentSchemaVersion].
const List<Migration> appMigrations = [
  MigrationV1InitialSchema(),
  MigrationV2SessionNotes(),
  MigrationV3AccountingSchema(),
  MigrationV4StageTimerBoxOwner(),
];
