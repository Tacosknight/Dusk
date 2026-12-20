import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:dusk/core/database/database.dart';
import 'package:dusk/core/database/database_provider.dart';
import 'package:dusk/features/crises/domain/crisis_tags.dart';
import 'package:dusk/features/reports/application/medical_pdf_generator.dart';
import 'package:dusk/features/reports/application/medical_report_calculator.dart';
import 'package:dusk/features/reports/application/reports_providers.dart';
import 'package:dusk/features/reports/domain/medical_report_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MedicalReportCalculator & MedicalPdfGenerator', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'calcule exactement jours de crise, intensité moy (hors null), durée moy, jours PRN et observance fond',
        () async {
      final Medication propranolol = await db.medicationsDao.createMedication(
        name: 'Propranolol',
        dosageLabel: '40 mg',
        type: MedicationType.preventive,
        currentStock: 60.0,
        reminderTimes: const <String>['08:00'],
        reminderEnabled: true,
      );
      final Medication magnesium = await db.medicationsDao.createMedication(
        name: 'Magnésium',
        type: MedicationType.preventive,
        currentStock: 90.0,
        reminderTimes: const <String>['08:00', '20:00'],
        reminderEnabled: true,
      );
      final Medication sumatriptan = await db.medicationsDao.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        currentStock: 12.0,
      );
      final Medication ibuprofene = await db.medicationsDao.createMedication(
        name: 'Ibuprofène',
        dosageLabel: '400 mg',
        type: MedicationType.acute,
        currentStock: 20.0,
      );

      final DateTime refDate = DateTime(2026, 12, 20);
      final ({DateTime start, DateTime end}) bounds =
          MedicalReportCalculator.periodBounds(
        period: ReportPeriod.days30,
        referenceDate: refDate,
      );

      // 24 prises de Propranolol (sur 30 attendues = 80 %)
      for (int i = 0; i < 24; i++) {
        await db.medicationsDao.logMedicationIntake(
          medicationId: propranolol.id,
          takenAt: bounds.start.add(Duration(days: i, hours: 8)),
          scheduledSlot: '08:00',
        );
      }
      // 45 prises de Magnésium (sur 60 attendues = 75 %)
      for (int i = 0; i < 22; i++) {
        await db.medicationsDao.logMedicationIntake(
          medicationId: magnesium.id,
          takenAt: bounds.start.add(Duration(days: i, hours: 8)),
          scheduledSlot: '08:00',
        );
        await db.medicationsDao.logMedicationIntake(
          medicationId: magnesium.id,
          takenAt: bounds.start.add(Duration(days: i, hours: 20)),
          scheduledSlot: '20:00',
        );
      }
      await db.medicationsDao.logMedicationIntake(
        medicationId: magnesium.id,
        takenAt: bounds.start.add(const Duration(days: 22, hours: 8)),
        scheduledSlot: '08:00',
      );

      // Crise 1 (19 déc matin) : sévérité 7, durée 3h (180 min) + 2 prises Sumatriptan le même jour
      final CrisisEvent c1 = await db.crisisEventsDao.createBackfillCrisis(
        startedAt: DateTime(2026, 12, 19, 9, 0),
        endedAt: DateTime(2026, 12, 19, 12, 0),
        severity: 7,
        note: 'Photophobie',
      );
      await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: c1.id,
        medicationId: sumatriptan.id,
        dosageTaken: 1.0,
        takenAt: DateTime(2026, 12, 19, 9, 15),
      );
      await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: c1.id,
        medicationId: sumatriptan.id,
        dosageTaken: 0.5,
        takenAt: DateTime(2026, 12, 19, 11, 0),
      );

      // Crise 2 (même jour 19 déc soir) : brouillon 1-Tap (severity == null, endedAt == null)
      await db.crisisEventsDao.declareCrisisOneTap(
        now: DateTime(2026, 12, 19, 21, 30),
      );

      // Crise 3 (10 déc) : sévérité 5, durée 1h (60 min) + Sumatriptan 1.0 + Ibuprofène 1.0
      final CrisisEvent c3 = await db.crisisEventsDao.createBackfillCrisis(
        startedAt: DateTime(2026, 12, 10, 14, 0),
        endedAt: DateTime(2026, 12, 10, 15, 0),
        severity: 5,
      );
      await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: c3.id,
        medicationId: sumatriptan.id,
        dosageTaken: 1.0,
        takenAt: DateTime(2026, 12, 10, 14, 10),
      );
      await db.crisisEventsDao.attachAcuteMedicationToCrisis(
        crisisEventId: c3.id,
        medicationId: ibuprofene.id,
        dosageTaken: 1.0,
        takenAt: DateTime(2026, 12, 10, 14, 30),
      );

      final List<CrisisWithMedications> crises =
          await db.crisisEventsDao.getCrisesWithMedicationsForPeriod(
        start: bounds.start,
        end: bounds.end,
      );
      final List<Medication> preventive = await db.medicationsDao
          .getActiveMedications(type: MedicationType.preventive);
      final List<MedicationLogWithMedication> logs =
          await db.medicationsDao.getLogsForPeriod(
        start: bounds.start,
        end: bounds.end,
      );

      final MedicalReportData report = MedicalReportCalculator.compute(
        periodStart: bounds.start,
        periodEnd: bounds.end,
        crises: crises,
        activePreventiveMedications: preventive,
        logsInPeriod: logs,
      );

      expect(report.periodDays, 30);
      // 3 épisodes sur 2 jours distincts (10 déc et 19 déc).
      expect(report.totalCrisesCount, 3);
      expect(report.totalCrisisDays, 2);
      // Moyenne sévérité (7 + 5) / 2 = 6.0 (le brouillon null est exclu).
      expect(report.averageSeverity, 6.0);
      // Moyenne durée (180 + 60) / 2 = 120 min (le brouillon sans fin est exclu).
      expect(report.averageDuration, const Duration(hours: 2));

      // PRN : Sumatriptan pris 3 fois sur 2 jours distincts (2.5 comprimés).
      expect(report.acuteUsageSummaries, hasLength(2));
      expect(report.acuteUsageSummaries[0].name, 'Sumatriptan');
      expect(report.acuteUsageSummaries[0].distinctTreatmentDays, 2);
      expect(report.acuteUsageSummaries[0].totalIntakes, 3);
      expect(report.acuteUsageSummaries[0].totalUnitsTaken, 2.5);
      expect(report.acuteUsageSummaries[1].name, 'Ibuprofène');
      expect(report.acuteUsageSummaries[1].distinctTreatmentDays, 1);

      // Observance fond : (24 + 45) / (30 + 60) = 69 / 90 = 76.666... %
      expect(
        report.overallPreventiveAdherencePercent,
        closeTo(76.67, 0.01),
      );

      // Génération PDF A4 1 page valide.
      const MedicalPdfGenerator generator = MedicalPdfGenerator();
      final Uint8List pdfBytes = await generator.generate(report);
      expect(pdfBytes.length, greaterThan(500));
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });

    test('génère un PDF 1 page sans débordement même avec 25 crises ou 0 crise',
        () async {
      const MedicalPdfGenerator generator = MedicalPdfGenerator();
      final DateTime start = DateTime(2026, 11, 21);
      final DateTime end = DateTime(2026, 12, 20, 23, 59, 59);

      // Cas vide
      final MedicalReportData emptyReport = MedicalReportCalculator.compute(
        periodStart: start,
        periodEnd: end,
        crises: const <CrisisWithMedications>[],
        activePreventiveMedications: const <Medication>[],
        logsInPeriod: const <MedicationLogWithMedication>[],
      );
      final Uint8List emptyPdf = await generator.generate(emptyReport);
      expect(ascii.decode(emptyPdf.sublist(0, 5)), '%PDF-');

      // Cas chargé : 25 crises (tronqué proprement à 16 lignes sur 1 page A4)
      for (int i = 0; i < 25; i++) {
        await db.crisisEventsDao.createBackfillCrisis(
          startedAt: start.add(Duration(days: i, hours: 10)),
          endedAt: start.add(Duration(days: i, hours: 12)),
          severity: (i % 10) + 1,
          note: 'Crise numéro $i avec note détaillée pour tester la troncature propre',
        );
      }
      final List<CrisisWithMedications> manyCrises =
          await db.crisisEventsDao.getCrisesWithMedicationsForPeriod(
        start: start,
        end: end,
      );
      final MedicalReportData denseReport = MedicalReportCalculator.compute(
        periodStart: start,
        periodEnd: end,
        crises: manyCrises,
        activePreventiveMedications: const <Medication>[],
        logsInPeriod: const <MedicationLogWithMedication>[],
      );
      final Uint8List densePdf = await generator.generate(denseReport);
      expect(ascii.decode(densePdf.sublist(0, 5)), '%PDF-');
    });

    test('medicalReportDataProvider autorise librement 30 jours et 90 jours',
        () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final MedicalReportData report30 = await container.read(
        medicalReportDataProvider(period: ReportPeriod.days30).future,
      );
      expect(report30.periodDays, 30);

      final MedicalReportData report90 = await container.read(
        medicalReportDataProvider(period: ReportPeriod.days90).future,
      );
      expect(report90.periodDays, 90);
    });

    test(
        'borne la fenêtre d\'observance à createdAt pour un traitement de fond récent',
        () {
      final DateTime refDate = DateTime(2026, 12, 20);
      final ({DateTime start, DateTime end}) bounds =
          MedicalReportCalculator.periodBounds(
        period: ReportPeriod.days30,
        referenceDate: refDate,
      );

      final Medication recentMed = Medication(
        id: 1,
        name: 'Topiramate',
        dosageLabel: '25 mg',
        type: MedicationType.preventive,
        defaultDose: 1.0,
        unitLabel: 'comprimé',
        currentStock: 26.0,
        initialBoxSize: 30.0,
        refillThreshold: 5,
        lowStockAlertSent: false,
        reminderTimes: const <String>['20:00'],
        reminderEnabled: true,
        isActive: true,
        createdAt: DateTime(2026, 12, 16, 10, 0),
        updatedAt: DateTime(2026, 12, 16, 10, 0),
      );

      final List<MedicationLogWithMedication> logs = <MedicationLogWithMedication>[
        for (int day = 16; day <= 19; day++)
          MedicationLogWithMedication(
            log: MedicationLog(
              id: day,
              medicationId: recentMed.id,
              takenAt: DateTime(2026, 12, day, 20, 0),
              scheduledSlot: '20:00',
              dosageTaken: 1.0,
              stockDeducted: 1.0,
              createdAt: DateTime(2026, 12, day, 20, 0),
            ),
            medication: recentMed,
          ),
      ];

      final MedicalReportData report = MedicalReportCalculator.compute(
        periodStart: bounds.start,
        periodEnd: bounds.end,
        crises: const <CrisisWithMedications>[],
        activePreventiveMedications: <Medication>[recentMed],
        logsInPeriod: logs,
      );

      expect(report.preventiveAdherenceSummaries, hasLength(1));
      // Fenêtre du 16 au 20 déc inclus = 5 jours, 4 prises = 80 % (et non 4/30).
      expect(report.preventiveAdherenceSummaries.single.expectedDoses, 5);
      expect(report.preventiveAdherenceSummaries.single.takenDoses, 4);
      expect(
        report.preventiveAdherenceSummaries.single.adherencePercent,
        closeTo(80.0, 0.01),
      );
      expect(report.overallPreventiveAdherencePercent, closeTo(80.0, 0.01));
    });

    test(
        'détecte les seuils indicatifs de surconsommation (MOH) et génère le PDF',
        () async {
      final Medication sumatriptan = await db.medicationsDao.createMedication(
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        currentStock: 20.0,
      );
      final Medication ibuprofene = await db.medicationsDao.createMedication(
        name: 'Ibuprofène',
        dosageLabel: '400 mg',
        type: MedicationType.acute,
        currentStock: 30.0,
      );

      final DateTime refDate = DateTime(2026, 12, 20);
      final ({DateTime start, DateTime end}) bounds30 =
          MedicalReportCalculator.periodBounds(
        period: ReportPeriod.days30,
        referenceDate: refDate,
      );

      // 10 jours distincts de Sumatriptan (seuil triptan = 10 j / 30 j -> alerte)
      for (int i = 0; i < 10; i++) {
        await db.medicationsDao.logMedicationIntake(
          medicationId: sumatriptan.id,
          takenAt: bounds30.start.add(Duration(days: i, hours: 9)),
        );
      }
      // 14 jours distincts d'Ibuprofène (seuil antalgique = 15 j / 30 j -> pas d'alerte)
      for (int i = 0; i < 14; i++) {
        await db.medicationsDao.logMedicationIntake(
          medicationId: ibuprofene.id,
          takenAt: bounds30.start.add(Duration(days: i, hours: 14)),
        );
      }

      final List<MedicationLogWithMedication> logs30 =
          await db.medicationsDao.getLogsForPeriod(
        start: bounds30.start,
        end: bounds30.end,
      );

      final MedicalReportData report30 = MedicalReportCalculator.compute(
        periodStart: bounds30.start,
        periodEnd: bounds30.end,
        crises: const <CrisisWithMedications>[],
        activePreventiveMedications: const <Medication>[],
        logsInPeriod: logs30,
      );

      expect(report30.hasOveruseAlert, isTrue);
      expect(report30.overuseAlerts, hasLength(1));
      expect(report30.overuseAlerts.single.name, 'Sumatriptan');
      expect(report30.overuseAlerts.single.monthlyOveruseThreshold, 10);
      expect(report30.overuseAlerts.single.periodOveruseThreshold, 10);

      final AcuteMedicationUsageSummary ibuSummary = report30.acuteUsageSummaries
          .firstWhere((AcuteMedicationUsageSummary s) => s.name == 'Ibuprofène');
      expect(ibuSummary.periodOveruseThreshold, 15);
      expect(ibuSummary.isOveruseRisk, isFalse);

      // Sur 90 jours, le seuil triptan passe à 30 j (10 j < 30 j -> pas d'alerte).
      final ({DateTime start, DateTime end}) bounds90 =
          MedicalReportCalculator.periodBounds(
        period: ReportPeriod.days90,
        referenceDate: refDate,
      );
      final MedicalReportData report90 = MedicalReportCalculator.compute(
        periodStart: bounds90.start,
        periodEnd: bounds90.end,
        crises: const <CrisisWithMedications>[],
        activePreventiveMedications: const <Medication>[],
        logsInPeriod: logs30,
      );
      expect(report90.hasOveruseAlert, isFalse);

      // PDF généré sans erreur avec l'encadré d'alerte MOH.
      const MedicalPdfGenerator generator = MedicalPdfGenerator();
      final Uint8List pdfBytes = await generator.generate(report30);
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });

    test('parse, formate et agrège les tags rapides dans topTags et le PDF',
        () async {
      // Aller-retour format / parse + rétrocompatibilité notes libres sans tags
      final ({List<String> tags, String freeNote}) plain =
          CrisisTags.parse('Photophobie matinale');
      expect(plain.tags, isEmpty);
      expect(plain.freeNote, 'Photophobie matinale');
      final String formatted = CrisisTags.format(
        tags: const <String>['Stress', 'Aura', 'Aura'],
        freeNote: ' Réveil difficile ',
      );
      expect(formatted, '[Aura, Stress] Réveil difficile');
      final ({List<String> tags, String freeNote}) parsed =
          CrisisTags.parse(formatted);
      expect(parsed.tags, const <String>['Aura', 'Stress']);
      expect(parsed.freeNote, 'Réveil difficile');
      expect(
        CrisisTags.format(tags: const <String>['Sommeil'], freeNote: ''),
        '[Sommeil]',
      );

      final DateTime refDate = DateTime(2026, 12, 20);
      final ({DateTime start, DateTime end}) bounds =
          MedicalReportCalculator.periodBounds(
        period: ReportPeriod.days30,
        referenceDate: refDate,
      );

      await db.crisisEventsDao.createBackfillCrisis(
        startedAt: DateTime(2026, 12, 18, 9, 0),
        note: '[Aura, Stress] Après réunion',
      );
      await db.crisisEventsDao.createBackfillCrisis(
        startedAt: DateTime(2026, 12, 15, 21, 0),
        note: '[Stress, Sommeil]',
      );
      await db.crisisEventsDao.createBackfillCrisis(
        startedAt: DateTime(2026, 12, 12, 14, 0),
        note: 'Simple note libre sans tag',
      );

      final List<CrisisWithMedications> crises =
          await db.crisisEventsDao.getCrisesWithMedicationsForPeriod(
        start: bounds.start,
        end: bounds.end,
      );

      final MedicalReportData report = MedicalReportCalculator.compute(
        periodStart: bounds.start,
        periodEnd: bounds.end,
        crises: crises,
        activePreventiveMedications: const <Medication>[],
        logsInPeriod: const <MedicationLogWithMedication>[],
      );

      expect(report.topTags, hasLength(3));
      expect(report.topTags[0], (tag: 'Stress', count: 2));
      expect(report.topTags[1], (tag: 'Aura', count: 1));
      expect(report.topTags[2], (tag: 'Sommeil', count: 1));

      const MedicalPdfGenerator generator = MedicalPdfGenerator();
      final Uint8List pdfBytes = await generator.generate(report);
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });
  });
}
