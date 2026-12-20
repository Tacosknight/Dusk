import 'package:drift/drift.dart';

import 'crisis_events_table.dart';
import 'medication_logs_table.dart';
import 'medications_table.dart';

/// Table de liaison entre une crise (`CrisisEvents`) et un traitement de crise
/// (`Medications` de type `acute` uniquement) accompagné de son log de stock.
@TableIndex(name: 'idx_crisis_meds_crisis_id', columns: {#crisisEventId})
@TableIndex(name: 'idx_crisis_meds_med_id', columns: {#medicationId})
@TableIndex(name: 'idx_crisis_meds_log_id', columns: {#medicationLogId})
class CrisisMedications extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get crisisEventId =>
      integer().references(CrisisEvents, #id, onDelete: KeyAction.cascade)();

  IntColumn get medicationId =>
      integer().references(Medications, #id, onDelete: KeyAction.cascade)();

  /// Référence vers l'entrée `MedicationLogs` créée atomiquement pour la
  /// décrémentation de stock (permet un Undo cohérent et sans fuite de stock).
  IntColumn get medicationLogId => integer()
      .nullable()
      .references(MedicationLogs, #id, onDelete: KeyAction.cascade)();

  RealColumn get dosageTaken => real().withDefault(const Constant(1.0))();

  DateTimeColumn get takenAt => dateTime()();

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (dosage_taken > 0)',
      ];
}
