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

  group('MedicationsDao — séparation Fond vs Crise & gestion atomique du stock', () {
    test('une prise de traitement de fond ne crée jamais de crise', () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Propranolol',
        dosageLabel: '40 mg',
        type: MedicationType.preventive,
        currentStock: 30.0,
        refillThreshold: 5,
        reminderTimes: const <String>['08:00'],
        reminderEnabled: true,
      );

      await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
        scheduledSlot: '08:00',
      );

      final List<CrisisEvent> crises = await db.crisisEventsDao.getAllCrises();
      final List<CrisisMedication> crisisLinks =
          await db.select(db.crisisMedications).get();
      expect(crises, isEmpty);
      expect(crisisLinks, isEmpty);
    });

    test('décrémente et restaure le stock avec demi-comprimé (0.5)', () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        defaultDose: 0.5,
        currentStock: 10.0,
        refillThreshold: 3,
      );

      final LogMedicationResult first =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
      );
      expect(first.previousStock, 10.0);
      expect(first.stockDeducted, 0.5);
      expect(first.newStock, 9.5);

      final LogMedicationResult second =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 0.5,
      );
      expect(second.newStock, 9.0);

      final UndoMedicationLogResult? undo =
          await db.medicationsDao.undoMedicationLog(second.log.id);
      expect(undo, isNotNull);
      expect(undo!.stockRestored, 0.5);
      expect(undo.restoredStock, 9.5);

      // Idempotence : annuler une seconde fois ne modifie rien.
      final UndoMedicationLogResult? secondUndo =
          await db.medicationsDao.undoMedicationLog(second.log.id);
      expect(secondUndo, isNull);

      final Medication? persisted =
          await db.medicationsDao.getMedicationById(med.id);
      expect(persisted!.currentStock, 9.5);
    });

    test('borne le stock à 0 en fin de boîte et rend le undo exact', () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Ibuprofène',
        dosageLabel: '400 mg',
        type: MedicationType.acute,
        currentStock: 0.5,
        refillThreshold: 2,
      );

      final LogMedicationResult intake =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
      );
      expect(intake.stockDeducted, 0.5);
      expect(intake.newStock, 0.0);

      final UndoMedicationLogResult? undo =
          await db.medicationsDao.undoMedicationLog(intake.log.id);
      expect(undo!.restoredStock, 0.5);
    });

    test('émet une notification de stock bas unique puis la réarme après recharge',
        () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Magnésium Bisglycinate',
        type: MedicationType.preventive,
        currentStock: 6.0,
        refillThreshold: 5,
      );

      // Passage de 6.0 -> 5.0 (<= seuil 5) : notification unique déclenchée.
      final LogMedicationResult crossing =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
      );
      expect(crossing.isLowStock, isTrue);
      expect(crossing.shouldNotifyLowStock, isTrue);
      expect(crossing.medication.lowStockAlertSent, isTrue);

      // Prise suivante (5.0 -> 4.0) : alerte UI active, pas de nouvelle notif.
      final LogMedicationResult stillLow =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
      );
      expect(stillLow.isLowStock, isTrue);
      expect(stillLow.shouldNotifyLowStock, isFalse);

      // Recharge au-dessus du seuil (4.0 -> 14.0) : drapeau réarmé.
      final Medication refilled = await db.medicationsDao.refillStock(
        medicationId: med.id,
        amountAdded: 10.0,
      );
      expect(refilled.currentStock, 14.0);
      expect(refilled.lowStockAlertSent, isFalse);
    });

    test('undo repassant au-dessus du seuil réarme le drapeau d\'alerte',
        () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Topiramate',
        type: MedicationType.preventive,
        currentStock: 5.5,
        refillThreshold: 5,
      );

      final LogMedicationResult intake =
          await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 0.5,
      );
      expect(intake.newStock, 5.0);
      expect(intake.shouldNotifyLowStock, isTrue);

      final UndoMedicationLogResult? undo =
          await db.medicationsDao.undoMedicationLog(intake.log.id);
      expect(undo!.restoredStock, 5.5);
      expect(undo.alertReset, isTrue);
      expect(undo.medication.lowStockAlertSent, isFalse);
    });

    test('watchLowStockMedications réagit en temps réel', () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Eletriptan',
        type: MedicationType.acute,
        currentStock: 3.0,
        refillThreshold: 2,
      );

      final Future<List<Medication>> nextAlertFuture =
          db.medicationsDao.watchLowStockMedications().firstWhere(
                (List<Medication> items) => items.isNotEmpty,
              );

      await db.medicationsDao.logMedicationIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
      );

      final List<Medication> lowStockItems = await nextAlertFuture;
      expect(lowStockItems.map((Medication m) => m.id), contains(med.id));
    });

    test('rejette une dose ou une recharge non strictement positive', () async {
      final Medication med = await db.medicationsDao.createMedication(
        name: 'Rizatriptan',
        type: MedicationType.acute,
        currentStock: 6.0,
      );

      await expectLater(
        db.medicationsDao.logMedicationIntake(
          medicationId: med.id,
          dosageTaken: 0.0,
        ),
        throwsA(isA<InvalidDosageException>()),
      );

      await expectLater(
        db.medicationsDao.refillStock(
          medicationId: med.id,
          amountAdded: -2.0,
        ),
        throwsA(isA<InvalidDosageException>()),
      );
    });
  });
}
