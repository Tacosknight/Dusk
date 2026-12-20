import 'package:drift/drift.dart';

import 'medications_table.dart';

/// Journal atomique des prises de médicaments (fond ou PRN).
///
/// La décrémentation de `Medications.currentStock` et l'insertion dans cette
/// table s'effectuent systématiquement dans la même transaction SQLite.
@TableIndex(
  name: 'idx_med_logs_med_taken_at',
  columns: {#medicationId, #takenAt},
)
@TableIndex(name: 'idx_med_logs_taken_at', columns: {#takenAt})
class MedicationLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get medicationId =>
      integer().references(Medications, #id, onDelete: KeyAction.cascade)();

  /// Horodatage effectif de la prise (clé de tri et de calcul d'observance).
  DateTimeColumn get takenAt => dateTime()();

  /// Créneau planifié optionnel pour le fond (ex: "08:00", "20:00").
  TextColumn get scheduledSlot => text().nullable()();

  /// Dose déclarée par l'utilisateur (ex: 0.5, 1.0, 2.0).
  RealColumn get dosageTaken => real().withDefault(const Constant(1.0))();

  /// Quantité réellement déduite du stock (<= dosageTaken en fin de boîte)
  /// afin de rendre tout Undo parfaitement réversible.
  RealColumn get stockDeducted => real().withDefault(const Constant(1.0))();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (dosage_taken > 0)',
        'CHECK (stock_deducted >= 0)',
      ];
}
