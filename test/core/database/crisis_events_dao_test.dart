import 'package:drift/native.dart';
import 'package:dusk/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('CrisisEventsDao — 1-Tap, backfill chronologique & PRN', () {
    test('déclaration 1-Tap crée immédiatement un brouillon sans intensité',
        () async {
      final DateTime now = DateTime(2026, 12, 20, 20, 34);
      final CrisisEvent draft =
          await db.crisisEventsDao.declareCrisisOneTap(now: now);

      expect(draft.startedAt, now);
      expect(draft.isDraft, isTrue);
      expect(draft.severity, isNull);
      expect(draft.endedAt, isNull);
    });

    test('complète un brouillon et valide les bornes intensité / durée',
        () async {
      final DateTime start = DateTime(2026, 12, 20, 14, 0);
      final CrisisEvent draft =
          await db.crisisEventsDao.declareCrisisOneTap(now: start);

      final CrisisEvent updated = await db.crisisEventsDao.updateCrisisEvent(
        crisisId: draft.id,
        endedAt: start.add(const Duration(hours: 3)),
        severity: 7,
        isDraft: false,
        note: 'Lumière forte + aura visuelle',
      );
      expect(updated.isDraft, isFalse);
      expect(updated.severity, 7);
      expect(updated.endedAt, start.add(const Duration(hours: 3)));
      expect(updated.note, 'Lumière forte + aura visuelle');

      await expectLater(
        db.crisisEventsDao.updateCrisisEvent(
          crisisId: draft.id,
          severity: 11,
        ),
        throwsA(isA<InvalidSeverityException>()),
      );

      await expectLater(
        db.crisisEventsDao.updateCrisisEvent(
          crisisId: draft.id,
          endedAt: start.subtract(const Duration(minutes: 1)),
        ),
        throwsA(isA<InvalidCrisisIntervalException>()),
      );
    });

    test('préserve toujours le tri startedAt DESC après insertions backfill',
        () async {
      final DateTime day0 = DateTime(2026, 12, 10, 9, 0);
      final DateTime dayMinus5 = DateTime(2026, 12, 5, 18, 0);
      final DateTime dayMinus2 = DateTime(2026, 12, 8, 21, 30);
      final DateTime dayPlus1 = DateTime(2026, 12, 11, 7, 15);

      // Ordre d'insertion volontairement désordonné.
      await db.crisisEventsDao.declareCrisisOneTap(now: day0);
      await db.crisisEventsDao.createBackfillCrisis(
        startedAt: dayMinus5,
        severity: 6,
      );
      await db.crisisEventsDao.createBackfillCrisis(
        startedAt: dayMinus2,
        severity: 8,
      );
      await db.crisisEventsDao.declareCrisisOneTap(now: dayPlus1);

      final List<CrisisEvent> ordered = await db.crisisEventsDao.getAllCrises();
      expect(
        ordered.map((CrisisEvent c) => c.startedAt).toList(),
        <DateTime>[dayPlus1, day0, dayMinus2, dayMinus5],
      );

      final List<CrisisWithMedications> periodOrdered =
          await db.crisisEventsDao.getCrisesWithMedicationsForPeriod(
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 31),
      );
      expect(
        periodOrdered.map((CrisisWithMedications c) => c.crisis.startedAt).toList(),
        <DateTime>[dayPlus1, day0, dayMinus2, dayMinus5],
      );
    });

    test('attache un traitement acute atomiquement et restaure au retrait',
        () async {
      final Medication acuteMed = await db.medicationsDao.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        currentStock: 6.0,
        refillThreshold: 2,
      );
      final CrisisEvent crisis = await db.crisisEventsDao.declareCrisisOneTap(
        now: DateTime(2026, 12, 19, 21, 30),
      );

      final AttachAcuteMedicationResult attached =
          await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: crisis.id,
        medicationId: acuteMed.id,
        dosageTaken: 0.5,
      );
      expect(attached.intakeResult.newStock, 5.5);

      final CrisisWithMedications? loaded =
          await db.crisisEventsDao.getCrisisWithMedications(crisis.id);
      expect(loaded, isNotNull);
      expect(loaded!.medications, hasLength(1));
      expect(loaded.medications.first.medication.id, acuteMed.id);

      final bool removed =
          await db.crisisEventsDao.removeAcuteMedicationFromCrisis(
        crisisMedicationId: attached.link.id,
      );
      expect(removed, isTrue);

      final Medication? afterRemove =
          await db.medicationsDao.getMedicationById(acuteMed.id);
      expect(afterRemove!.currentStock, 6.0);
    });

    test('refuse d\'attacher un traitement de fond à une crise (rollback)',
        () async {
      final Medication preventiveMed = await db.medicationsDao.createMedication(
        name: 'Propranolol',
        dosageLabel: '40 mg',
        type: MedicationType.preventive,
        currentStock: 20.0,
      );
      final CrisisEvent crisis = await db.crisisEventsDao.declareCrisisOneTap(
        now: DateTime(2026, 12, 19, 22, 0),
      );

      await expectLater(
        db.crisisEventsDao.attachAcuteMedicationToCrisis(
          crisisEventId: crisis.id,
          medicationId: preventiveMed.id,
        ),
        throwsA(isA<MedicationTypeMismatchException>()),
      );

      final Medication? untouched =
          await db.medicationsDao.getMedicationById(preventiveMed.id);
      expect(untouched!.currentStock, 20.0);

      final CrisisWithMedications? loaded =
          await db.crisisEventsDao.getCrisisWithMedications(crisis.id);
      expect(loaded!.medications, isEmpty);
    });

    test('supprimer une crise restaure le stock des prises PRN liées', () async {
      final Medication acuteMed = await db.medicationsDao.createMedication(
        name: 'Zolmitriptan',
        type: MedicationType.acute,
        currentStock: 4.0,
        refillThreshold: 1,
      );
      final CrisisEvent crisis = await db.crisisEventsDao.declareCrisisOneTap(
        now: DateTime(2026, 12, 18, 15, 0),
      );

      await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: crisis.id,
        medicationId: acuteMed.id,
        dosageTaken: 1.0,
      );

      final bool deleted = await db.crisisEventsDao.deleteCrisisEvent(
        crisis.id,
        restoreAcuteStock: true,
      );
      expect(deleted, isTrue);

      final Medication? restored =
          await db.medicationsDao.getMedicationById(acuteMed.id);
      expect(restored!.currentStock, 4.0);
    });
  });
}
