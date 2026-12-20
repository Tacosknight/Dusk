import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../exceptions.dart';
import '../stock_calculator.dart';
import '../tables/crisis_medications_table.dart';
import '../tables/medication_logs_table.dart';
import '../tables/medications_table.dart';

part 'medications_dao.drift.dart';

/// Résultat atomique retourné après l'enregistrement d'une prise.
class LogMedicationResult {
  const LogMedicationResult({
    required this.log,
    required this.medication,
    required this.previousStock,
    required this.newStock,
    required this.stockDeducted,
    required this.isLowStock,
    required this.shouldNotifyLowStock,
  });

  final MedicationLog log;
  final Medication medication;
  final double previousStock;
  final double newStock;
  final double stockDeducted;

  /// Vrai si `newStock <= medication.refillThreshold` (affichage bannière UI).
  final bool isLowStock;

  /// Vrai uniquement lors du franchissement à la baisse du seuil afin de
  /// déclencher UNE notification locale unique (non répétitive en boucle).
  final bool shouldNotifyLowStock;
}

/// Résultat atomique retourné après l'annulation (undo) d'une prise.
class UndoMedicationLogResult {
  const UndoMedicationLogResult({
    required this.undoneLog,
    required this.medication,
    required this.previousStock,
    required this.restoredStock,
    required this.stockRestored,
    required this.alertReset,
  });

  final MedicationLog undoneLog;
  final Medication medication;
  final double previousStock;
  final double restoredStock;
  final double stockRestored;

  /// Vrai si le stock est repassé au-dessus du seuil et que le drapeau d'alerte
  /// a été réinitialisé.
  final bool alertReset;
}

/// Prise de médicament enrichie des informations du médicament associé.
class MedicationLogWithMedication {
  const MedicationLogWithMedication({
    required this.log,
    required this.medication,
  });

  final MedicationLog log;
  final Medication medication;
}

/// DAO des médicaments, des prises et de la gestion atomique des stocks.
@DriftAccessor(tables: [Medications, MedicationLogs, CrisisMedications])
class MedicationsDao extends DatabaseAccessor<AppDatabase>
    with _$MedicationsDaoMixin {
  MedicationsDao(super.db);

  // ---------------------------------------------------------------------------
  // CRUD Médicaments
  // ---------------------------------------------------------------------------

  Future<Medication> createMedication({
    required String name,
    required MedicationType type,
    required double currentStock,
    String dosageLabel = '',
    double defaultDose = 1.0,
    String unitLabel = 'comprimé',
    double? initialBoxSize,
    int refillThreshold = 5,
    List<String> reminderTimes = const <String>[],
    bool reminderEnabled = false,
  }) async {
    if (defaultDose <= 0) {
      throw InvalidDosageException(defaultDose);
    }
    final double normalizedStock = StockCalculator.roundStock(
      currentStock < 0 ? 0.0 : currentStock,
    );
    final double normalizedDose = StockCalculator.roundStock(defaultDose);
    final double? normalizedBoxSize = initialBoxSize == null
        ? null
        : StockCalculator.roundStock(initialBoxSize);
    final DateTime now = DateTime.now();

    return into(medications).insertReturning(
      MedicationsCompanion.insert(
        name: name.trim(),
        dosageLabel: Value(dosageLabel.trim()),
        type: type,
        defaultDose: Value(normalizedDose),
        unitLabel: Value(unitLabel.trim()),
        currentStock: normalizedStock,
        initialBoxSize: Value(normalizedBoxSize),
        refillThreshold: Value(refillThreshold < 0 ? 0 : refillThreshold),
        lowStockAlertSent: const Value(false),
        reminderTimes: Value(List<String>.unmodifiable(reminderTimes)),
        reminderEnabled: Value(reminderEnabled),
        isActive: const Value(true),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<Medication?> getMedicationById(int medicationId) {
    return (select(medications)..where((tbl) => tbl.id.equals(medicationId)))
        .getSingleOrNull();
  }

  Stream<List<Medication>> watchActiveMedications({MedicationType? type}) {
    final SimpleSelectStatement<$MedicationsTable, Medication> query =
        select(medications)
          ..where((tbl) {
            final Expression<bool> activeFilter = tbl.isActive.equals(true);
            if (type == null) {
              return activeFilter;
            }
            return activeFilter & tbl.type.equalsValue(type);
          })
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.name),
            (tbl) => OrderingTerm.asc(tbl.id),
          ]);
    return query.watch();
  }

  Future<List<Medication>> getActiveMedications({MedicationType? type}) {
    final SimpleSelectStatement<$MedicationsTable, Medication> query =
        select(medications)
          ..where((tbl) {
            final Expression<bool> activeFilter = tbl.isActive.equals(true);
            if (type == null) {
              return activeFilter;
            }
            return activeFilter & tbl.type.equalsValue(type);
          })
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.name),
            (tbl) => OrderingTerm.asc(tbl.id),
          ]);
    return query.get();
  }

  /// Observe tous les médicaments actifs dont `currentStock <= refillThreshold`.
  Stream<List<Medication>> watchLowStockMedications() {
    final SimpleSelectStatement<$MedicationsTable, Medication> query =
        select(medications)
          ..where(
            (tbl) =>
                tbl.isActive.equals(true) &
                tbl.currentStock.isSmallerOrEqual(
                  tbl.refillThreshold.cast<double>(),
                ),
          )
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.currentStock),
            (tbl) => OrderingTerm.asc(tbl.name),
          ]);
    return query.watch();
  }

  Future<Medication> updateMedication({
    required int medicationId,
    String? name,
    String? dosageLabel,
    MedicationType? type,
    double? defaultDose,
    String? unitLabel,
    double? currentStock,
    double? initialBoxSize,
    int? refillThreshold,
    List<String>? reminderTimes,
    bool? reminderEnabled,
    bool? isActive,
  }) async {
    return transaction(() async {
      final Medication? existing = await getMedicationById(medicationId);
      if (existing == null) {
        throw MedicationNotFoundException(medicationId);
      }
      if (defaultDose != null && defaultDose <= 0) {
        throw InvalidDosageException(defaultDose);
      }

      final double nextStock = currentStock == null
          ? existing.currentStock
          : StockCalculator.roundStock(currentStock < 0 ? 0.0 : currentStock);
      final int nextThreshold = refillThreshold == null
          ? existing.refillThreshold
          : (refillThreshold < 0 ? 0 : refillThreshold);

      final bool resetAlert =
          existing.lowStockAlertSent && nextStock > nextThreshold;

      await (update(medications)..where((tbl) => tbl.id.equals(medicationId)))
          .write(
        MedicationsCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          dosageLabel: dosageLabel == null
              ? const Value.absent()
              : Value(dosageLabel.trim()),
          type: type == null ? const Value.absent() : Value(type),
          defaultDose: defaultDose == null
              ? const Value.absent()
              : Value(StockCalculator.roundStock(defaultDose)),
          unitLabel: unitLabel == null
              ? const Value.absent()
              : Value(unitLabel.trim()),
          currentStock: currentStock == null
              ? const Value.absent()
              : Value(nextStock),
          initialBoxSize: initialBoxSize == null
              ? const Value.absent()
              : Value(StockCalculator.roundStock(initialBoxSize)),
          refillThreshold: refillThreshold == null
              ? const Value.absent()
              : Value(nextThreshold),
          lowStockAlertSent:
              resetAlert ? const Value(false) : const Value.absent(),
          reminderTimes: reminderTimes == null
              ? const Value.absent()
              : Value(List<String>.unmodifiable(reminderTimes)),
          reminderEnabled: reminderEnabled == null
              ? const Value.absent()
              : Value(reminderEnabled),
          isActive: isActive == null ? const Value.absent() : Value(isActive),
          updatedAt: Value(DateTime.now()),
        ),
      );

      return (await getMedicationById(medicationId))!;
    });
  }

  Future<bool> archiveMedication(int medicationId) async {
    final int updated =
        await (update(medications)..where((tbl) => tbl.id.equals(medicationId)))
            .write(
      MedicationsCompanion(
        isActive: const Value(false),
        reminderEnabled: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return updated > 0;
  }

  // ---------------------------------------------------------------------------
  // Prises, Undo & Recharge (Transactions SQLite atomiques)
  // ---------------------------------------------------------------------------

  /// Enregistre une prise et décrémente le stock dans une transaction atomique.
  ///
  /// Règle métier critique n°1 : cette méthode ne crée JAMAIS d'événement dans
  /// `crisis_events` ni dans `crisis_medications`.
  Future<LogMedicationResult> logMedicationIntake({
    required int medicationId,
    double? dosageTaken,
    DateTime? takenAt,
    String? scheduledSlot,
    String? notes,
  }) async {
    return transaction(() async {
      final Medication? med = await getMedicationById(medicationId);
      if (med == null) {
        throw MedicationNotFoundException(medicationId);
      }

      final double requestedDose =
          StockCalculator.roundStock(dosageTaken ?? med.defaultDose);
      if (requestedDose <= 0) {
        throw InvalidDosageException(requestedDose);
      }

      final ({double stockDeducted, double newStock}) deduction =
          StockCalculator.computeDeduction(
        currentStock: med.currentStock,
        requestedDose: requestedDose,
      );

      final bool isLowStock = deduction.newStock <= med.refillThreshold;
      final bool shouldNotifyLowStock = StockCalculator.shouldNotifyLowStock(
        newStock: deduction.newStock,
        refillThreshold: med.refillThreshold,
        alreadySent: med.lowStockAlertSent,
      );
      final bool nextLowStockAlertSent =
          med.lowStockAlertSent || shouldNotifyLowStock;

      final DateTime now = DateTime.now();
      final DateTime effectiveTakenAt = takenAt ?? now;

      await (update(medications)..where((tbl) => tbl.id.equals(medicationId)))
          .write(
        MedicationsCompanion(
          currentStock: Value(deduction.newStock),
          lowStockAlertSent: Value(nextLowStockAlertSent),
          updatedAt: Value(now),
        ),
      );

      final MedicationLog createdLog =
          await into(medicationLogs).insertReturning(
        MedicationLogsCompanion.insert(
          medicationId: medicationId,
          takenAt: effectiveTakenAt,
          scheduledSlot: Value(scheduledSlot),
          dosageTaken: Value(requestedDose),
          stockDeducted: Value(deduction.stockDeducted),
          notes: Value(notes),
          createdAt: Value(now),
        ),
      );

      final Medication updatedMed = (await getMedicationById(medicationId))!;

      return LogMedicationResult(
        log: createdLog,
        medication: updatedMed,
        previousStock: med.currentStock,
        newStock: deduction.newStock,
        stockDeducted: deduction.stockDeducted,
        isLowStock: isLowStock,
        shouldNotifyLowStock: shouldNotifyLowStock,
      );
    });
  }

  /// Annule une prise et ré-incrémente exactement `stockDeducted` en atomique.
  ///
  /// Retourne `null` si le log est déjà supprimé / introuvable (idempotence).
  Future<UndoMedicationLogResult?> undoMedicationLog(int logId) async {
    return transaction(() async {
      final MedicationLog? log = await (select(medicationLogs)
            ..where((tbl) => tbl.id.equals(logId)))
          .getSingleOrNull();
      if (log == null) {
        return null;
      }

      final Medication? med = await getMedicationById(log.medicationId);
      if (med == null) {
        throw MedicationNotFoundException(log.medicationId);
      }

      // Suppression explicite d'un éventuel lien crise -> prise PRN avant le log.
      await (delete(crisisMedications)
            ..where((tbl) => tbl.medicationLogId.equals(logId)))
          .go();

      await (delete(medicationLogs)..where((tbl) => tbl.id.equals(logId))).go();

      final double restoredStock = StockCalculator.computeRestoration(
        currentStock: med.currentStock,
        stockDeducted: log.stockDeducted,
      );
      final bool alertReset =
          med.lowStockAlertSent && restoredStock > med.refillThreshold;

      await (update(medications)..where((tbl) => tbl.id.equals(med.id))).write(
        MedicationsCompanion(
          currentStock: Value(restoredStock),
          lowStockAlertSent:
              alertReset ? const Value(false) : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final Medication updatedMed = (await getMedicationById(med.id))!;

      return UndoMedicationLogResult(
        undoneLog: log,
        medication: updatedMed,
        previousStock: med.currentStock,
        restoredStock: restoredStock,
        stockRestored: log.stockDeducted,
        alertReset: alertReset,
      );
    });
  }

  /// Recharge le stock d'un médicament et réarme l'alerte de stock bas si le
  /// niveau repasse au-dessus de `refillThreshold`.
  Future<Medication> refillStock({
    required int medicationId,
    required double amountAdded,
  }) async {
    final double normalizedAmount = StockCalculator.roundStock(amountAdded);
    if (normalizedAmount <= 0) {
      throw InvalidDosageException(normalizedAmount);
    }

    return transaction(() async {
      final Medication? med = await getMedicationById(medicationId);
      if (med == null) {
        throw MedicationNotFoundException(medicationId);
      }

      final double nextStock = StockCalculator.roundStock(
        med.currentStock + normalizedAmount,
      );
      final bool resetAlert = nextStock > med.refillThreshold;

      await (update(medications)..where((tbl) => tbl.id.equals(medicationId)))
          .write(
        MedicationsCompanion(
          currentStock: Value(nextStock),
          lowStockAlertSent:
              resetAlert ? const Value(false) : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );

      return (await getMedicationById(medicationId))!;
    });
  }

  // ---------------------------------------------------------------------------
  // Requêtes du journal des prises
  // ---------------------------------------------------------------------------

  Future<List<MedicationLogWithMedication>> getLogsForPeriod({
    required DateTime start,
    required DateTime end,
    MedicationType? type,
  }) async {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(medicationLogs).join([
      innerJoin(
        medications,
        medications.id.equalsExp(medicationLogs.medicationId),
      ),
    ])
          ..where(
            medicationLogs.takenAt.isBiggerOrEqualValue(start) &
                medicationLogs.takenAt.isSmallerOrEqualValue(end) &
                (type == null
                    ? const Constant<bool>(true)
                    : medications.type.equalsValue(type)),
          )
          ..orderBy([
            OrderingTerm.desc(medicationLogs.takenAt),
            OrderingTerm.desc(medicationLogs.id),
          ]);

    final List<TypedResult> rows = await query.get();
    return rows
        .map(
          (TypedResult row) => MedicationLogWithMedication(
            log: row.readTable(medicationLogs),
            medication: row.readTable(medications),
          ),
        )
        .toList(growable: false);
  }

  Stream<List<MedicationLogWithMedication>> watchLogsForDay(DateTime day) {
    final DateTime startOfDay = DateTime(day.year, day.month, day.day);
    final DateTime endOfDay = DateTime(
      day.year,
      day.month,
      day.day,
      23,
      59,
      59,
      999,
    );

    final JoinedSelectStatement<HasResultSet, dynamic> query =
        select(medicationLogs).join([
      innerJoin(
        medications,
        medications.id.equalsExp(medicationLogs.medicationId),
      ),
    ])
          ..where(
            medicationLogs.takenAt.isBiggerOrEqualValue(startOfDay) &
                medicationLogs.takenAt.isSmallerOrEqualValue(endOfDay),
          )
          ..orderBy([
            OrderingTerm.desc(medicationLogs.takenAt),
            OrderingTerm.desc(medicationLogs.id),
          ]);

    return query.watch().map(
          (List<TypedResult> rows) => rows
              .map(
                (TypedResult row) => MedicationLogWithMedication(
                  log: row.readTable(medicationLogs),
                  medication: row.readTable(medications),
                ),
              )
              .toList(growable: false),
        );
  }
}
