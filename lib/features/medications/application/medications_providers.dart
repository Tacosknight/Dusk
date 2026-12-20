import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/notifications/low_stock_notifier.dart';
import '../domain/medication_models.dart';

part 'medications_providers.g.dart';

DateTime _normalizeDay(DateTime date) => DateTime(date.year, date.month, date.day);

@riverpod
Stream<List<Medication>> activeMedications(
  Ref ref, {
  MedicationType? type,
}) {
  return ref.watch(medicationsDaoProvider).watchActiveMedications(type: type);
}

@riverpod
Stream<List<Medication>> preventiveMedications(Ref ref) {
  return ref
      .watch(medicationsDaoProvider)
      .watchActiveMedications(type: MedicationType.preventive);
}

@riverpod
Stream<List<Medication>> acuteMedications(Ref ref) {
  return ref
      .watch(medicationsDaoProvider)
      .watchActiveMedications(type: MedicationType.acute);
}

/// Flux réactif des médicaments actifs dont `currentStock <= refillThreshold`.
@riverpod
Stream<List<Medication>> lowStockMedications(Ref ref) {
  return ref.watch(medicationsDaoProvider).watchLowStockMedications();
}

@riverpod
Stream<List<MedicationLogWithMedication>> logsForDay(Ref ref, DateTime day) {
  return ref.watch(medicationsDaoProvider).watchLogsForDay(_normalizeDay(day));
}

/// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).
@riverpod
Future<List<DailyPreventiveItem>> dailyPreventiveChecklist(
  Ref ref,
  DateTime day,
) async {
  final DateTime normalizedDay = _normalizeDay(day);
  final List<Medication> meds =
      await ref.watch(preventiveMedicationsProvider.future);
  final List<MedicationLogWithMedication> logs =
      await ref.watch(logsForDayProvider(normalizedDay).future);

  final List<DailyPreventiveItem> items = <DailyPreventiveItem>[];
  for (final Medication med in meds) {
    final List<MedicationLog> medLogs = logs
        .where((MedicationLogWithMedication e) => e.medication.id == med.id)
        .map((MedicationLogWithMedication e) => e.log)
        .toList(growable: false);

    if (med.reminderTimes.isEmpty) {
      items.add(
        DailyPreventiveItem(
          medication: med,
          scheduledSlot: null,
          log: medLogs.isNotEmpty ? medLogs.first : null,
        ),
      );
      continue;
    }

    final Set<int> matchedLogIds = <int>{};
    for (final String slot in med.reminderTimes) {
      MedicationLog? match;
      for (final MedicationLog candidate in medLogs) {
        if (matchedLogIds.contains(candidate.id)) {
          continue;
        }
        if (candidate.scheduledSlot == slot) {
          match = candidate;
          matchedLogIds.add(candidate.id);
          break;
        }
      }
      items.add(
        DailyPreventiveItem(
          medication: med,
          scheduledSlot: slot,
          log: match,
        ),
      );
    }
  }

  items.sort((DailyPreventiveItem a, DailyPreventiveItem b) {
    final String slotA = a.scheduledSlot ?? '99:99';
    final String slotB = b.scheduledSlot ?? '99:99';
    final int slotCmp = slotA.compareTo(slotB);
    if (slotCmp != 0) {
      return slotCmp;
    }
    return a.medication.name.compareTo(b.medication.name);
  });

  return List<DailyPreventiveItem>.unmodifiable(items);
}

/// Contrôleur des cas d'usage Médicaments (CRUD, prise atomique, Undo, recharge).
///
/// `keepAlive: true` indispensable en Riverpod 3 pour éviter la destruction
/// du `Ref` pendant un `await` SQLite appelé via `ref.read(...)`.
@Riverpod(keepAlive: true)
class MedicationsController extends _$MedicationsController {
  @override
  void build() {}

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
  }) {
    return ref.read(medicationsDaoProvider).createMedication(
          name: name,
          type: type,
          currentStock: currentStock,
          dosageLabel: dosageLabel,
          defaultDose: defaultDose,
          unitLabel: unitLabel,
          initialBoxSize: initialBoxSize,
          refillThreshold: refillThreshold,
          reminderTimes: reminderTimes,
          reminderEnabled: reminderEnabled,
        );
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
  }) {
    return ref.read(medicationsDaoProvider).updateMedication(
          medicationId: medicationId,
          name: name,
          dosageLabel: dosageLabel,
          type: type,
          defaultDose: defaultDose,
          unitLabel: unitLabel,
          currentStock: currentStock,
          initialBoxSize: initialBoxSize,
          refillThreshold: refillThreshold,
          reminderTimes: reminderTimes,
          reminderEnabled: reminderEnabled,
          isActive: isActive,
        );
  }

  Future<bool> archiveMedication(int medicationId) {
    return ref.read(medicationsDaoProvider).archiveMedication(medicationId);
  }

  /// Valide une prise, décrémente le stock en atomique et émet l'alerte de
  /// renouvellement locale unique si le seuil vient d'être franchi.
  ///
  /// Ne crée jamais de `CrisisEvent` (séparation stricte Fond vs Crise).
  Future<LogMedicationResult> logIntake({
    required int medicationId,
    double? dosageTaken,
    DateTime? takenAt,
    String? scheduledSlot,
    String? notes,
  }) async {
    final LogMedicationResult result =
        await ref.read(medicationsDaoProvider).logMedicationIntake(
              medicationId: medicationId,
              dosageTaken: dosageTaken,
              takenAt: takenAt,
              scheduledSlot: scheduledSlot,
              notes: notes,
            );

    if (result.shouldNotifyLowStock) {
      await ref.read(lowStockProvider).showLowStockAlert(result.medication);
    }

    return result;
  }

  /// Annule une prise et ré-incrémente le stock dans la même transaction SQLite.
  Future<UndoMedicationLogResult?> undoLastIntake(int logId) {
    return ref.read(medicationsDaoProvider).undoMedicationLog(logId);
  }

  /// Recharge le stock et réarme la notification de renouvellement si le stock
  /// repasse au-dessus de `refillThreshold`.
  Future<Medication> refillStock({
    required int medicationId,
    required double amountAdded,
  }) {
    return ref.read(medicationsDaoProvider).refillStock(
          medicationId: medicationId,
          amountAdded: amountAdded,
        );
  }
}
