import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/notifications/low_stock_notifier.dart';
import '../domain/crisis_calendar_day.dart';

part 'crises_providers.g.dart';

/// Entrée de traitement PRN à rattacher lors de la création d'une crise backfill.
typedef BackfillAcuteMedicationInput = ({
  int medicationId,
  double? dosageTaken,
  DateTime? takenAt,
  String? notes,
});

/// Flux chronologique de toutes les crises (`startedAt DESC, id DESC`).
@riverpod
Stream<List<CrisisEvent>> allCrises(Ref ref) {
  return ref.watch(crisisEventsDaoProvider).watchAllCrises();
}

/// Flux de la crise ouverte la plus récente (`endedAt IS NULL`).
@riverpod
Stream<CrisisEvent?> latestOpenCrisis(Ref ref) {
  return ref.watch(crisisEventsDaoProvider).watchLatestOpenCrisis();
}

/// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).
@riverpod
Stream<List<CrisisEvent>> crisesForMonth(
  Ref ref, {
  required int year,
  required int month,
}) {
  final DateTime start = DateTime(year, month, 1);
  final DateTime end = DateTime(year, month + 1, 0, 23, 59, 59, 999);
  return ref
      .watch(crisisEventsDaoProvider)
      .watchCrisesForPeriod(start: start, end: end);
}

/// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).
@riverpod
Future<List<CrisisWithMedications>> crisesWithMedicationsForPeriod(
  Ref ref, {
  required DateTime start,
  required DateTime end,
}) {
  return ref
      .watch(crisisEventsDaoProvider)
      .getCrisesWithMedicationsForPeriod(start: start, end: end);
}

/// Détail complet d'une crise (avec ses traitements de crise associés).
@riverpod
Future<CrisisWithMedications?> crisisDetail(Ref ref, int crisisId) {
  return ref.watch(crisisEventsDaoProvider).getCrisisWithMedications(crisisId);
}

/// Agrégation par jour du mois pour le calendrier (crises + observance fond).
@riverpod
Future<Map<int, CrisisCalendarDay>> monthlyCalendarSummary(
  Ref ref, {
  required int year,
  required int month,
}) async {
  final DateTime start = DateTime(year, month, 1);
  final DateTime end = DateTime(year, month + 1, 0, 23, 59, 59, 999);
  final int daysInMonth = end.day;

  final List<CrisisEvent> crises = await ref
      .watch(crisisEventsDaoProvider)
      .getCrisesForPeriod(start: start, end: end);
  final List<Medication> preventiveMeds = await ref
      .watch(medicationsDaoProvider)
      .getActiveMedications(type: MedicationType.preventive);
  final List<MedicationLogWithMedication> preventiveLogs = await ref
      .watch(medicationsDaoProvider)
      .getLogsForPeriod(
        start: start,
        end: end,
        type: MedicationType.preventive,
      );

  final int expectedDailyPreventive = preventiveMeds.fold<int>(
    0,
    (int sum, Medication med) =>
        sum + (med.reminderTimes.isEmpty ? 1 : med.reminderTimes.length),
  );

  final Map<int, List<CrisisEvent>> crisesByDay = <int, List<CrisisEvent>>{};
  for (final CrisisEvent crisis in crises) {
    crisesByDay.putIfAbsent(crisis.startedAt.day, () => <CrisisEvent>[]).add(
          crisis,
        );
  }

  final Map<int, int> preventiveTakenByDay = <int, int>{};
  for (final MedicationLogWithMedication entry in preventiveLogs) {
    final int day = entry.log.takenAt.day;
    preventiveTakenByDay[day] = (preventiveTakenByDay[day] ?? 0) + 1;
  }

  final Map<int, CrisisCalendarDay> result = <int, CrisisCalendarDay>{};
  for (int day = 1; day <= daysInMonth; day++) {
    result[day] = CrisisCalendarDay(
      date: DateTime(year, month, day),
      crises: List<CrisisEvent>.unmodifiable(
        crisesByDay[day] ?? const <CrisisEvent>[],
      ),
      preventiveTakenCount: preventiveTakenByDay[day] ?? 0,
      preventiveExpectedCount: expectedDailyPreventive,
    );
  }

  return Map<int, CrisisCalendarDay>.unmodifiable(result);
}

/// Contrôleur des cas d'usage Crises (1-Tap, brouillon, backfill, PRN).
///
/// `keepAlive: true` indispensable en Riverpod 3 : sinon le contrôleur est
/// disposé pendant un `await` SQLite appelé via `ref.read(...)`, provoquant
/// une `UnmountedRefException` avant le retour UI (vibration / snackbar / pop).
@Riverpod(keepAlive: true)
class CrisesController extends _$CrisesController {
  @override
  void build() {}

  /// Action 1-Tap : insère immédiatement un brouillon (`isDraft: true`, `severity: null`).
  Future<CrisisEvent> declareOneTap({DateTime? now}) {
    return ref.read(crisisEventsDaoProvider).declareCrisisOneTap(now: now);
  }

  /// Complète un brouillon 1-Tap ou met à jour une crise existante.
  Future<CrisisEvent> completeDraftOrUpdate({
    required int crisisId,
    DateTime? startedAt,
    DateTime? endedAt,
    bool clearEndedAt = false,
    int? severity,
    bool clearSeverity = false,
    bool isDraft = false,
    String? note,
    bool clearNote = false,
  }) async {
    final CrisisEvent updated =
        await ref.read(crisisEventsDaoProvider).updateCrisisEvent(
              crisisId: crisisId,
              startedAt: startedAt,
              endedAt: endedAt,
              clearEndedAt: clearEndedAt,
              severity: severity,
              clearSeverity: clearSeverity,
              isDraft: isDraft,
              note: note,
              clearNote: clearNote,
            );
    ref.invalidate(crisisDetailProvider(crisisId));
    return updated;
  }

  /// Enregistre une crise rétroactive (backfill) avec ses éventuels PRN.
  Future<CrisisEvent> createBackfill({
    required DateTime startedAt,
    DateTime? endedAt,
    int? severity,
    String? note,
    bool isDraft = false,
    List<BackfillAcuteMedicationInput> acuteMedications =
        const <BackfillAcuteMedicationInput>[],
  }) async {
    final CrisisEvent crisis =
        await ref.read(crisisEventsDaoProvider).createBackfillCrisis(
              startedAt: startedAt,
              endedAt: endedAt,
              severity: severity,
              note: note,
              isDraft: isDraft,
            );

    for (final BackfillAcuteMedicationInput acute in acuteMedications) {
      await attachAcuteMedication(
        crisisEventId: crisis.id,
        medicationId: acute.medicationId,
        dosageTaken: acute.dosageTaken,
        takenAt: acute.takenAt ?? startedAt,
        notes: acute.notes,
      );
    }

    return crisis;
  }

  /// Rattache un traitement `acute` à une crise, décrémente le stock en atomique
  /// et déclenche l'alerte de stock bas unique si le seuil est franchi.
  Future<AttachAcuteMedicationResult> attachAcuteMedication({
    required int crisisEventId,
    required int medicationId,
    double? dosageTaken,
    DateTime? takenAt,
    String? notes,
  }) async {
    final AttachAcuteMedicationResult result =
        await ref.read(crisisEventsDaoProvider).attachAcuteMedicationToCrisis(
              crisisEventId: crisisEventId,
              medicationId: medicationId,
              dosageTaken: dosageTaken,
              takenAt: takenAt,
              notes: notes,
            );

    if (result.intakeResult.shouldNotifyLowStock) {
      await ref
          .read(lowStockProvider)
          .showLowStockAlert(result.intakeResult.medication);
    }

    ref.invalidate(crisisDetailProvider(crisisEventId));
    return result;
  }

  /// Retire un traitement PRN d'une crise et restaure le stock si demandé.
  Future<bool> removeAcuteMedication({
    required int crisisEventId,
    required int crisisMedicationId,
    bool restoreStock = true,
  }) async {
    final bool removed = await ref
        .read(crisisEventsDaoProvider)
        .removeAcuteMedicationFromCrisis(
          crisisMedicationId: crisisMedicationId,
          restoreStock: restoreStock,
        );
    ref.invalidate(crisisDetailProvider(crisisEventId));
    return removed;
  }

  /// Supprime une crise en restaurant optionnellement le stock des PRN liés.
  Future<bool> deleteCrisis(
    int crisisId, {
    bool restoreAcuteStock = true,
  }) async {
    final bool deleted = await ref
        .read(crisisEventsDaoProvider)
        .deleteCrisisEvent(
          crisisId,
          restoreAcuteStock: restoreAcuteStock,
        );
    ref.invalidate(crisisDetailProvider(crisisId));
    return deleted;
  }
}
