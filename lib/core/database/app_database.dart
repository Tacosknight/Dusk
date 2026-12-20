import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'converters/reminder_times_converter.dart';
import 'daos/crisis_events_dao.dart';
import 'daos/medications_dao.dart';
import 'enums.dart';
import 'tables/crisis_events_table.dart';
import 'tables/crisis_medications_table.dart';
import 'tables/medication_logs_table.dart';
import 'tables/medications_table.dart';

part 'app_database.drift.dart';

/// Base de données locale SQLite (Drift) — 100 % hors-ligne.
@DriftDatabase(
  tables: [
    Medications,
    MedicationLogs,
    CrisisEvents,
    CrisisMedications,
  ],
  daos: [
    MedicationsDao,
    CrisisEventsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Constructeur de production stockant `dusk_db` dans le dossier applicatif.
  AppDatabase() : super(_openConnection());

  /// Constructeur injectable pour les tests unitaires (`NativeDatabase.memory()`).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        beforeOpen: (OpeningDetails details) async {
          // Indispensable pour appliquer ON DELETE CASCADE et l'intégrité référentielle.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'dusk_db');
  }
}
