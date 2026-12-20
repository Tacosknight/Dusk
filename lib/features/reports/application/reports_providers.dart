import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/medical_report_models.dart';
import 'local_backup_service.dart';
import 'medical_pdf_generator.dart';
import 'medical_report_calculator.dart';

part 'reports_providers.g.dart';

@Riverpod(keepAlive: true)
MedicalPdfGenerator medicalPdfGenerator(Ref ref) {
  return const MedicalPdfGenerator();
}

@Riverpod(keepAlive: true)
LocalBackupService localBackupService(Ref ref) {
  return LocalBackupService(ref.watch(appDatabaseProvider));
}

/// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).
@riverpod
Future<MedicalReportData> medicalReportData(
  Ref ref, {
  required ReportPeriod period,
  DateTime? referenceDate,
}) async {
  final ({DateTime start, DateTime end}) bounds =
      MedicalReportCalculator.periodBounds(
    period: period,
    referenceDate: referenceDate,
  );

  final CrisisEventsDao crisisDao = ref.watch(crisisEventsDaoProvider);
  final MedicationsDao medDao = ref.watch(medicationsDaoProvider);

  final List<CrisisWithMedications> crises =
      await crisisDao.getCrisesWithMedicationsForPeriod(
    start: bounds.start,
    end: bounds.end,
  );
  final List<Medication> activePreventive = await medDao.getActiveMedications(
    type: MedicationType.preventive,
  );
  final List<MedicationLogWithMedication> logs = await medDao.getLogsForPeriod(
    start: bounds.start,
    end: bounds.end,
  );

  return MedicalReportCalculator.compute(
    periodStart: bounds.start,
    periodEnd: bounds.end,
    crises: crises,
    activePreventiveMedications: activePreventive,
    logsInPeriod: logs,
  );
}
