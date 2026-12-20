import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../exceptions.dart';
import '../tables/crisis_events_table.dart';
import '../tables/crisis_medications_table.dart';
import '../tables/medication_logs_table.dart';
import '../tables/medications_table.dart';
import 'medications_dao.dart';

part 'crisis_events_dao.drift.dart';

/// Détail d'un traitement de crise rattaché à un `CrisisEvent`.
class CrisisMedicationDetail {
  const CrisisMedicationDetail({
    required this.link,
    required this.medication,
  });

  final CrisisMedication link;
  final Medication medication;
}

/// Événement de crise accompagné de tous ses traitements de crise (PRN).
class CrisisWithMedications {
  const CrisisWithMedications({
    required this.crisis,
    required this.medications,
  });

  final CrisisEvent crisis;
  final List<CrisisMedicationDetail> medications;

  /// Durée calculée si la crise est terminée, sinon `null`.
  Duration? get duration {
    final DateTime? end = crisis.endedAt;
    if (end == null) {
      return null;
    }
    return end.difference(crisis.startedAt);
  }
}

/// Résultat atomique du rattachement d'un traitement de crise à une crise.
class AttachAcuteMedicationResult {
  const AttachAcuteMedicationResult({
    required this.link,
    required this.intakeResult,
  });

  final CrisisMedication link;
  final LogMedicationResult intakeResult;
}

/// DAO des événements de crise (1-Tap, édition brouillon, backfill, PRN).
///
/// Invariant chronologique : toutes les listes sont triées par
/// `startedAt DESC, id DESC`, jamais par `id` ni `createdAt`.
@DriftAccessor(
  tables: [CrisisEvents, CrisisMedications, Medications, MedicationLogs],
)
class CrisisEventsDao extends DatabaseAccessor<AppDatabase>
    with _$CrisisEventsDaoMixin {
  CrisisEventsDao(super.db);

  static void _validateSeverity(int? severity) {
    if (severity != null && (severity < 1 || severity > 10)) {
      throw InvalidSeverityException(severity);
    }
  }

  static void _validateInterval(DateTime startedAt, DateTime? endedAt) {
    if (endedAt != null && endedAt.isBefore(startedAt)) {
      throw InvalidCrisisIntervalException(
        startedAt: startedAt,
        endedAt: endedAt,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Création & édition (1-Tap, Backfill, Brouillon)
  // ---------------------------------------------------------------------------

  /// Règle métier n°2 : déclare immédiatement un brouillon de crise en 1-Tap.
  Future<CrisisEvent> declareCrisisOneTap({DateTime? now}) {
    final DateTime timestamp = now ?? DateTime.now();
    return into(crisisEvents).insertReturning(
      CrisisEventsCompanion.insert(
        startedAt: timestamp,
        endedAt: const Value(null),
        severity: const Value(null),
        isDraft: const Value(true),
        note: const Value(null),
        createdAt: Value(timestamp),
        updatedAt: Value(timestamp),
      ),
    );
  }

  /// Crée une crise sur n'importe quelle date passée (backfill) sans altérer
  /// l'ordre chronologique des requêtes.
  Future<CrisisEvent> createBackfillCrisis({
    required DateTime startedAt,
    DateTime? endedAt,
    int? severity,
    String? note,
    bool isDraft = false,
  }) {
    _validateSeverity(severity);
    _validateInterval(startedAt, endedAt);

    final DateTime now = DateTime.now();
    final String? trimmedNote = note?.trim();

    return into(crisisEvents).insertReturning(
      CrisisEventsCompanion.insert(
        startedAt: startedAt,
        endedAt: Value(endedAt),
        severity: Value(severity),
        isDraft: Value(isDraft),
        note: Value(
          trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
        ),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// Met à jour une crise (ex: compléter un brouillon 1-Tap).
  Future<CrisisEvent> updateCrisisEvent({
    required int crisisId,
    DateTime? startedAt,
    DateTime? endedAt,
    bool clearEndedAt = false,
    int? severity,
    bool clearSeverity = false,
    bool? isDraft,
    String? note,
    bool clearNote = false,
  }) async {
    return transaction(() async {
      final CrisisEvent? existing = await getCrisisById(crisisId);
      if (existing == null) {
        throw CrisisEventNotFoundException(crisisId);
      }

      final DateTime nextStartedAt = startedAt ?? existing.startedAt;
      final DateTime? nextEndedAt =
          clearEndedAt ? null : (endedAt ?? existing.endedAt);
      final int? nextSeverity =
          clearSeverity ? null : (severity ?? existing.severity);

      _validateSeverity(nextSeverity);
      _validateInterval(nextStartedAt, nextEndedAt);

      final String? trimmedNote = note?.trim();
      final Value<String?> noteValue = clearNote
          ? const Value<String?>(null)
          : (note == null
              ? const Value<String?>.absent()
              : Value<String?>(
                  trimmedNote == null || trimmedNote.isEmpty
                      ? null
                      : trimmedNote,
                ));

      await (update(crisisEvents)..where((tbl) => tbl.id.equals(crisisId)))
          .write(
        CrisisEventsCompanion(
          startedAt: Value(nextStartedAt),
          endedAt: Value(nextEndedAt),
          severity: Value(nextSeverity),
          isDraft: isDraft == null ? const Value.absent() : Value(isDraft),
          note: noteValue,
          updatedAt: Value(DateTime.now()),
        ),
      );

      return (await getCrisisById(crisisId))!;
    });
  }

  // ---------------------------------------------------------------------------
  // Association atomique des traitements de crise (PRN / acute uniquement)
  // ---------------------------------------------------------------------------

  /// Rattache un traitement `acute` à une crise, enregistre la prise et
  /// décrémente le stock dans une transaction SQLite atomique.
  ///
  /// Lève [MedicationTypeMismatchException] si le médicament est de type
  /// `preventive` (garantit la séparation stricte Fond vs Crise).
  Future<AttachAcuteMedicationResult> attachAcuteMedicationToCrisis({
    required int crisisEventId,
    required int medicationId,
    double? dosageTaken,
    DateTime? takenAt,
    String? notes,
  }) async {
    return transaction(() async {
      final CrisisEvent? crisis = await getCrisisById(crisisEventId);
      if (crisis == null) {
        throw CrisisEventNotFoundException(crisisEventId);
      }

      final Medication? med =
          await attachedDatabase.medicationsDao.getMedicationById(medicationId);
      if (med == null) {
        throw MedicationNotFoundException(medicationId);
      }

      if (med.type != MedicationType.acute) {
        throw MedicationTypeMismatchException(
          expected: MedicationType.acute,
          actual: med.type,
          operation: 'attachAcuteMedicationToCrisis',
        );
      }

      final DateTime effectiveTakenAt = takenAt ?? DateTime.now();

      final LogMedicationResult intakeResult =
          await attachedDatabase.medicationsDao.logMedicationIntake(
        medicationId: medicationId,
        dosageTaken: dosageTaken,
        takenAt: effectiveTakenAt,
        notes: notes,
      );

      final CrisisMedication link =
          await into(crisisMedications).insertReturning(
        CrisisMedicationsCompanion.insert(
          crisisEventId: crisisEventId,
          medicationId: medicationId,
          medicationLogId: Value(intakeResult.log.id),
          dosageTaken: Value(intakeResult.log.dosageTaken),
          takenAt: effectiveTakenAt,
        ),
      );

      return AttachAcuteMedicationResult(
        link: link,
        intakeResult: intakeResult,
      );
    });
  }

  /// Retire un traitement PRN d'une crise et restaure son stock si demandé.
  Future<bool> removeAcuteMedicationFromCrisis({
    required int crisisMedicationId,
    bool restoreStock = true,
  }) async {
    return transaction(() async {
      final CrisisMedication? link = await (select(crisisMedications)
            ..where((tbl) => tbl.id.equals(crisisMedicationId)))
          .getSingleOrNull();
      if (link == null) {
        return false;
      }

      final int? logId = link.medicationLogId;
      if (restoreStock && logId != null) {
        // undoMedicationLog supprime le lien crisisMedications + le log et
        // ré-incrémente le stock atomiquement.
        await attachedDatabase.medicationsDao.undoMedicationLog(logId);
      } else {
        await (delete(crisisMedications)
              ..where((tbl) => tbl.id.equals(crisisMedicationId)))
            .go();
      }
      return true;
    });
  }

  /// Supprime une crise en restaurant optionnellement le stock des prises PRN.
  Future<bool> deleteCrisisEvent(
    int crisisId, {
    bool restoreAcuteStock = true,
  }) async {
    return transaction(() async {
      final CrisisEvent? existing = await getCrisisById(crisisId);
      if (existing == null) {
        return false;
      }

      if (restoreAcuteStock) {
        final List<CrisisMedication> links = await (select(crisisMedications)
              ..where((tbl) => tbl.crisisEventId.equals(crisisId)))
            .get();
        for (final CrisisMedication link in links) {
          final int? logId = link.medicationLogId;
          if (logId != null) {
            await attachedDatabase.medicationsDao.undoMedicationLog(logId);
          }
        }
      }

      final int deleted = await (delete(crisisEvents)
            ..where((tbl) => tbl.id.equals(crisisId)))
          .go();
      return deleted > 0;
    });
  }

  // ---------------------------------------------------------------------------
  // Requêtes chronologiques strictes (TOUJOURS startedAt DESC, id DESC)
  // ---------------------------------------------------------------------------

  Future<CrisisEvent?> getCrisisById(int crisisId) {
    return (select(crisisEvents)..where((tbl) => tbl.id.equals(crisisId)))
        .getSingleOrNull();
  }

  Stream<List<CrisisEvent>> watchAllCrises() {
    final SimpleSelectStatement<$CrisisEventsTable, CrisisEvent> query =
        select(crisisEvents)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.startedAt),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]);
    return query.watch();
  }

  /// Surveille la crise ouverte la plus récente (`endedAt IS NULL`),
  /// utile pour afficher un bandeau de clôture / complétion rapide sur l'Accueil.
  Stream<CrisisEvent?> watchLatestOpenCrisis() {
    final SimpleSelectStatement<$CrisisEventsTable, CrisisEvent> query =
        select(crisisEvents)
          ..where((tbl) => tbl.endedAt.isNull())
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.startedAt),
            (tbl) => OrderingTerm.desc(tbl.id),
          ])
          ..limit(1);
    return query.watchSingleOrNull();
  }

  Future<List<CrisisEvent>> getAllCrises() {
    final SimpleSelectStatement<$CrisisEventsTable, CrisisEvent> query =
        select(crisisEvents)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.startedAt),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]);
    return query.get();
  }

  Stream<List<CrisisEvent>> watchCrisesForPeriod({
    required DateTime start,
    required DateTime end,
  }) {
    final SimpleSelectStatement<$CrisisEventsTable, CrisisEvent> query =
        select(crisisEvents)
          ..where(
            (tbl) =>
                tbl.startedAt.isBiggerOrEqualValue(start) &
                tbl.startedAt.isSmallerOrEqualValue(end),
          )
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.startedAt),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]);
    return query.watch();
  }

  Future<List<CrisisEvent>> getCrisesForPeriod({
    required DateTime start,
    required DateTime end,
  }) {
    final SimpleSelectStatement<$CrisisEventsTable, CrisisEvent> query =
        select(crisisEvents)
          ..where(
            (tbl) =>
                tbl.startedAt.isBiggerOrEqualValue(start) &
                tbl.startedAt.isSmallerOrEqualValue(end),
          )
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.startedAt),
            (tbl) => OrderingTerm.desc(tbl.id),
          ]);
    return query.get();
  }

  /// Retourne une crise enrichie de ses traitements de crise triés par `takenAt`.
  Future<CrisisWithMedications?> getCrisisWithMedications(int crisisId) async {
    final CrisisEvent? crisis = await getCrisisById(crisisId);
    if (crisis == null) {
      return null;
    }

    final List<TypedResult> rows = await (select(crisisMedications).join([
      innerJoin(
        medications,
        medications.id.equalsExp(crisisMedications.medicationId),
      ),
    ])
          ..where(crisisMedications.crisisEventId.equals(crisisId))
          ..orderBy([
            OrderingTerm.asc(crisisMedications.takenAt),
            OrderingTerm.asc(crisisMedications.id),
          ]))
        .get();

    final List<CrisisMedicationDetail> details = rows
        .map(
          (TypedResult row) => CrisisMedicationDetail(
            link: row.readTable(crisisMedications),
            medication: row.readTable(medications),
          ),
        )
        .toList(growable: false);

    return CrisisWithMedications(crisis: crisis, medications: details);
  }

  /// Retourne toutes les crises de la période avec leurs traitements PRN,
  /// strictement triées par `startedAt DESC, id DESC`.
  Future<List<CrisisWithMedications>> getCrisesWithMedicationsForPeriod({
    required DateTime start,
    required DateTime end,
  }) async {
    final List<CrisisEvent> crises = await getCrisesForPeriod(
      start: start,
      end: end,
    );
    if (crises.isEmpty) {
      return const <CrisisWithMedications>[];
    }

    final List<int> crisisIds =
        crises.map((CrisisEvent c) => c.id).toList(growable: false);

    final List<TypedResult> rows = await (select(crisisMedications).join([
      innerJoin(
        medications,
        medications.id.equalsExp(crisisMedications.medicationId),
      ),
    ])
          ..where(crisisMedications.crisisEventId.isIn(crisisIds))
          ..orderBy([
            OrderingTerm.asc(crisisMedications.takenAt),
            OrderingTerm.asc(crisisMedications.id),
          ]))
        .get();

    final Map<int, List<CrisisMedicationDetail>> grouped =
        <int, List<CrisisMedicationDetail>>{};
    for (final TypedResult row in rows) {
      final CrisisMedication link = row.readTable(crisisMedications);
      final Medication med = row.readTable(medications);
      grouped.putIfAbsent(link.crisisEventId, () => <CrisisMedicationDetail>[]).add(
            CrisisMedicationDetail(link: link, medication: med),
          );
    }

    return crises
        .map(
          (CrisisEvent crisis) => CrisisWithMedications(
            crisis: crisis,
            medications: List<CrisisMedicationDetail>.unmodifiable(
              grouped[crisis.id] ?? const <CrisisMedicationDetail>[],
            ),
          ),
        )
        .toList(growable: false);
  }
}
