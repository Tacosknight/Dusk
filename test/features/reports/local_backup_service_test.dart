import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dusk/core/database/database.dart';
import 'package:dusk/features/reports/application/local_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('LocalBackupService — export/restore JSON versionné (schemaVersion: 1)',
      () {
    late AppDatabase sourceDb;
    late AppDatabase targetDb;

    setUp(() {
      sourceDb = AppDatabase.forTesting(NativeDatabase.memory());
      targetDb = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    test('sérialise et restaure fidèlement les 4 tables et l\'ordre chronologique',
        () async {
      final Medication preventive =
          await sourceDb.medicationsDao.createMedication(
        name: 'Propranolol',
        dosageLabel: '40 mg',
        type: MedicationType.preventive,
        currentStock: 21.5,
        initialBoxSize: 30.0,
        refillThreshold: 5,
        reminderTimes: const <String>['08:00', '20:00'],
        reminderEnabled: true,
      );
      final Medication acute = await sourceDb.medicationsDao.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        defaultDose: 0.5,
        currentStock: 3.0,
        refillThreshold: 2,
      );

      await sourceDb.medicationsDao.logMedicationIntake(
        medicationId: preventive.id,
        dosageTaken: 0.5,
        takenAt: DateTime(2026, 12, 20, 8, 0),
        scheduledSlot: '08:00',
      );

      final CrisisEvent recent = await sourceDb.crisisEventsDao
          .declareCrisisOneTap(now: DateTime(2026, 12, 20, 14, 0));
      final CrisisEvent past = await sourceDb.crisisEventsDao
          .createBackfillCrisis(
        startedAt: DateTime(2026, 12, 10, 21, 0),
        endedAt: DateTime(2026, 12, 11, 0, 0),
        severity: 8,
        note: 'Manque de sommeil',
      );
      await sourceDb.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: past.id,
        medicationId: acute.id,
        dosageTaken: 0.5,
        takenAt: DateTime(2026, 12, 10, 21, 15),
      );

      final LocalBackupService exporter = LocalBackupService(sourceDb);
      final String jsonBackup = await exporter.exportToJsonString();

      final Map<String, Object?> decoded =
          jsonDecode(jsonBackup) as Map<String, Object?>;
      expect(decoded['schemaVersion'], 1);
      expect(decoded['app'], 'dusk');

      final LocalBackupService importer = LocalBackupService(targetDb);
      final BackupRestoreSummary summary =
          await importer.restoreFromJsonString(jsonBackup);

      expect(summary.schemaVersion, 1);
      expect(summary.medicationsCount, 2);
      expect(summary.medicationLogsCount, 2);
      expect(summary.crisisEventsCount, 2);
      expect(summary.crisisMedicationsCount, 1);

      final Medication? restoredPreventive =
          await targetDb.medicationsDao.getMedicationById(preventive.id);
      expect(restoredPreventive, isNotNull);
      expect(restoredPreventive!.currentStock, 21.0);
      expect(restoredPreventive.reminderTimes, <String>['08:00', '20:00']);

      final Medication? restoredAcute =
          await targetDb.medicationsDao.getMedicationById(acute.id);
      expect(restoredAcute!.currentStock, 2.5);

      final List<CrisisEvent> restoredCrises =
          await targetDb.crisisEventsDao.getAllCrises();
      expect(
        restoredCrises.map((CrisisEvent c) => c.id).toList(),
        <int>[recent.id, past.id],
      );
      expect(restoredCrises.first.isDraft, isTrue);
      expect(restoredCrises.first.severity, isNull);

      final CrisisWithMedications? restoredPastDetail =
          await targetDb.crisisEventsDao.getCrisisWithMedications(past.id);
      expect(restoredPastDetail!.medications, hasLength(1));
      expect(restoredPastDetail.medications.first.medication.id, acute.id);
    });

    test(
        'rejette un JSON invalide, version inconnue ou FK cassée sans écraser la base existante',
        () async {
      await targetDb.medicationsDao.createMedication(
        name: 'Donnée existante protégée',
        type: MedicationType.preventive,
        currentStock: 15.0,
      );

      final LocalBackupService service = LocalBackupService(targetDb);

      // 1. JSON malformé
      await expectLater(
        service.restoreFromJsonString('{not valid json'),
        throwsA(isA<BackupValidationException>()),
      );

      // 2. Version de schéma non supportée
      final String badVersion = jsonEncode(<String, Object?>{
        'schemaVersion': 99,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'data': <String, Object?>{
          'medications': <Object?>[],
          'medicationLogs': <Object?>[],
          'crisisEvents': <Object?>[],
          'crisisMedications': <Object?>[],
        },
      });
      await expectLater(
        service.restoreFromJsonString(badVersion),
        throwsA(isA<BackupValidationException>()),
      );

      // 3. Clé étrangère cassée (medicationLog pointant vers un medicationId inexistant)
      final String brokenFk = jsonEncode(<String, Object?>{
        'schemaVersion': 1,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'data': <String, Object?>{
          'medications': <Object?>[],
          'medicationLogs': <Object?>[
            <String, Object?>{
              'id': 1,
              'medicationId': 9999,
              'takenAt': DateTime(2026, 12, 20).toUtc().toIso8601String(),
              'scheduledSlot': null,
              'dosageTaken': 1.0,
              'stockDeducted': 1.0,
              'notes': null,
              'createdAt': DateTime(2026, 12, 20).toUtc().toIso8601String(),
            },
          ],
          'crisisEvents': <Object?>[],
          'crisisMedications': <Object?>[],
        },
      });
      await expectLater(
        service.restoreFromJsonString(brokenFk),
        throwsA(isA<BackupValidationException>()),
      );

      // Vérifier que les données existantes sont 100 % intactes !
      final List<Medication> intactMeds =
          await targetDb.medicationsDao.getActiveMedications();
      expect(intactMeds, hasLength(1));
      expect(intactMeds.single.name, 'Donnée existante protégée');
    });
  });
}
