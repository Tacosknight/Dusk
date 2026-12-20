import 'package:drift/native.dart';
import 'package:dusk/core/database/database.dart';
import 'package:dusk/core/database/database_provider.dart';
import 'package:dusk/core/notifications/low_stock_notifier.dart';
import 'package:dusk/features/medications/application/medications_providers.dart';
import 'package:dusk/features/medications/domain/medication_models.dart';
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

  group('MedicationsController & Riverpod providers', () {
    test('prise de fond met à jour la checklist du jour sans créer de crise',
        () async {
      final MedicationsController controller =
          container.read(medicationsControllerProvider.notifier);

      final Medication med = await controller.createMedication(
        name: 'Propranolol',
        dosageLabel: '40 mg',
        type: MedicationType.preventive,
        currentStock: 20.0,
        refillThreshold: 5,
        reminderTimes: const <String>['08:00', '20:00'],
        reminderEnabled: true,
      );

      final DateTime day = DateTime(2026, 12, 20, 8, 5);
      final LogMedicationResult result = await controller.logIntake(
        medicationId: med.id,
        dosageTaken: 1.0,
        takenAt: day,
        scheduledSlot: '08:00',
      );
      expect(result.newStock, 19.0);

      // Garder le provider actif (Riverpod 3 auto-dispose) avant lecture.
      container.listen(
        dailyPreventiveChecklistProvider(day),
        (Object? _, Object? __) {},
      );

      final List<DailyPreventiveItem> items =
          await container.read(dailyPreventiveChecklistProvider(day).future);
      expect(items, hasLength(2));
      expect(items[0].scheduledSlot, '08:00');
      expect(items[0].isTaken, isTrue);
      expect(items[0].log?.id, result.log.id);
      expect(items[1].scheduledSlot, '20:00');
      expect(items[1].isTaken, isFalse);

      // Séparation stricte : aucune crise créée.
      final List<CrisisEvent> crises = await db.crisisEventsDao.getAllCrises();
      expect(crises, isEmpty);
    });

    test('prise 0.5 comprimé + undo restaure exactement le stock', () async {
      final MedicationsController controller =
          container.read(medicationsControllerProvider.notifier);

      final Medication med = await controller.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        defaultDose: 0.5,
        currentStock: 8.0,
        refillThreshold: 2,
      );

      final LogMedicationResult intake = await controller.logIntake(
        medicationId: med.id,
        dosageTaken: 0.5,
      );
      expect(intake.newStock, 7.5);

      final UndoMedicationLogResult? undo =
          await controller.undoLastIntake(intake.log.id);
      expect(undo, isNotNull);
      expect(undo!.restoredStock, 8.0);
    });

    test(
        'notifie le stock bas une seule fois puis réarme après recharge du stock',
        () async {
      final MedicationsController controller =
          container.read(medicationsControllerProvider.notifier);

      final Medication med = await controller.createMedication(
        name: 'Magnésium',
        type: MedicationType.preventive,
        currentStock: 6.0,
        refillThreshold: 5,
      );

      // 6 -> 5 : franchit le seuil => 1 notification.
      await controller.logIntake(medicationId: med.id, dosageTaken: 1.0);
      expect(notifier.alertedMedications, hasLength(1));

      // 5 -> 4 : déjà sous le seuil => aucune notification supplémentaire.
      await controller.logIntake(medicationId: med.id, dosageTaken: 1.0);
      expect(notifier.alertedMedications, hasLength(1));

      // Recharge 4 -> 7 (> seuil 5), puis nouvelle baisse 7 -> 5 : réarmé.
      await controller.refillStock(medicationId: med.id, amountAdded: 3.0);
      await controller.logIntake(medicationId: med.id, dosageTaken: 2.0);
      expect(notifier.alertedMedications, hasLength(2));
    });
  });
}
