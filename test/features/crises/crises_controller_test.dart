import 'package:drift/native.dart';
import 'package:dusk/core/database/database.dart';
import 'package:dusk/core/database/database_provider.dart';
import 'package:dusk/core/notifications/low_stock_notifier.dart';
import 'package:dusk/features/crises/application/crises_providers.dart';
import 'package:dusk/features/crises/domain/crisis_calendar_day.dart';
import 'package:dusk/features/medications/application/medications_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeLowStockNotifier implements LowStockNotifier {
  final List<Medication> alertedMedications = <Medication>[];

  @override
  Future<void> showLowStockAlert(Medication medication) async {
    alertedMedications.add(medication);
  }
}

void main() {
  late AppDatabase db;
  late _FakeLowStockNotifier notifier;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    notifier = _FakeLowStockNotifier();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        lowStockProvider.overrideWithValue(notifier),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('CrisesController & Riverpod providers', () {
    test('1-Tap crée un brouillon puis completeDraftOrUpdate le finalise',
        () async {
      final CrisesController controller =
          container.read(crisesControllerProvider.notifier);

      final DateTime start = DateTime(2026, 12, 20, 14, 0);
      final CrisisEvent draft = await controller.declareOneTap(now: start);
      expect(draft.isDraft, isTrue);
      expect(draft.severity, isNull);

      final CrisisEvent finalized = await controller.completeDraftOrUpdate(
        crisisId: draft.id,
        endedAt: start.add(const Duration(hours: 2, minutes: 30)),
        severity: 8,
        note: 'Stress + manque de sommeil',
      );
      expect(finalized.isDraft, isFalse);
      expect(finalized.severity, 8);
      expect(finalized.note, 'Stress + manque de sommeil');
    });

    test('backfill avec PRN conserve le tri startedAt DESC et notifie stock bas',
        () async {
      final MedicationsController medController =
          container.read(medicationsControllerProvider.notifier);
      final CrisesController crisisController =
          container.read(crisesControllerProvider.notifier);

      final Medication sumatriptan = await medController.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        currentStock: 3.0,
        refillThreshold: 2,
      );

      final DateTime recent = DateTime(2026, 12, 20, 10, 0);
      final DateTime pastOld = DateTime(2026, 12, 5, 21, 0);
      final DateTime pastMid = DateTime(2026, 12, 12, 18, 30);

      await crisisController.declareOneTap(now: recent);
      await crisisController.createBackfill(
        startedAt: pastOld,
        endedAt: pastOld.add(const Duration(hours: 4)),
        severity: 7,
        acuteMedications: <BackfillAcuteMedicationInput>[
          (
            medicationId: sumatriptan.id,
            dosageTaken: 1.0,
            takenAt: pastOld.add(const Duration(minutes: 15)),
            notes: null,
          ),
        ],
      );
      await crisisController.createBackfill(
        startedAt: pastMid,
        severity: 5,
        acuteMedications: <BackfillAcuteMedicationInput>[
          (
            medicationId: sumatriptan.id,
            dosageTaken: 0.5,
            takenAt: pastMid,
            notes: null,
          ),
        ],
      );

      // Stock passé de 3.0 -> 2.0 (notif #1) -> 1.5 (pas de 2e notif).
      final Medication? updatedMed =
          await db.medicationsDao.getMedicationById(sumatriptan.id);
      expect(updatedMed!.currentStock, 1.5);
      expect(notifier.alertedMedications, hasLength(1));

      // Ordre strict startedAt DESC malgré insertions désordonnées.
      container.listen(allCrisesProvider, (Object? _, Object? __) {});
      final List<CrisisEvent> crises =
          await container.read(allCrisesProvider.future);
      expect(
        crises.map((CrisisEvent c) => c.startedAt).toList(),
        <DateTime>[recent, pastMid, pastOld],
      );
    });

    test('refuse un médicament preventive et restaure le stock au retrait PRN',
        () async {
      final MedicationsController medController =
          container.read(medicationsControllerProvider.notifier);
      final CrisesController crisisController =
          container.read(crisesControllerProvider.notifier);

      final Medication preventive = await medController.createMedication(
        name: 'Propranolol',
        type: MedicationType.preventive,
        currentStock: 20.0,
      );
      final Medication acute = await medController.createMedication(
        name: 'Ibuprofène',
        type: MedicationType.acute,
        currentStock: 10.0,
      );
      final CrisisEvent crisis = await crisisController.declareOneTap(
        now: DateTime(2026, 12, 19, 21, 0),
      );

      await expectLater(
        crisisController.attachAcuteMedication(
          crisisEventId: crisis.id,
          medicationId: preventive.id,
        ),
        throwsA(isA<MedicationTypeMismatchException>()),
      );

      final AttachAcuteMedicationResult attached =
          await crisisController.attachAcuteMedication(
        crisisEventId: crisis.id,
        medicationId: acute.id,
        dosageTaken: 0.5,
      );
      expect(attached.intakeResult.newStock, 9.5);

      await crisisController.removeAcuteMedication(
        crisisEventId: crisis.id,
        crisisMedicationId: attached.link.id,
      );

      final Medication? restored =
          await db.medicationsDao.getMedicationById(acute.id);
      expect(restored!.currentStock, 10.0);
    });

    test('monthlyCalendarSummary agrège crises et observance du traitement de fond',
        () async {
      final MedicationsController medController =
          container.read(medicationsControllerProvider.notifier);
      final CrisesController crisisController =
          container.read(crisesControllerProvider.notifier);

      final Medication preventive = await medController.createMedication(
        name: 'Propranolol',
        type: MedicationType.preventive,
        currentStock: 30.0,
        reminderTimes: const <String>['08:00'],
      );

      await medController.logIntake(
        medicationId: preventive.id,
        takenAt: DateTime(2026, 12, 18, 8, 0),
        scheduledSlot: '08:00',
      );
      await crisisController.createBackfill(
        startedAt: DateTime(2026, 12, 19, 21, 30),
        severity: 7,
      );

      final Map<int, CrisisCalendarDay> summary = await container.read(
        monthlyCalendarSummaryProvider(year: 2026, month: 12).future,
      );
      expect(summary.length, 31);
      expect(summary[18]!.hasCrisis, isFalse);
      expect(summary[18]!.allPreventiveTaken, isTrue);
      expect(summary[19]!.hasCrisis, isTrue);
      expect(summary[19]!.maxSeverity, 7);
    });
  });
}
