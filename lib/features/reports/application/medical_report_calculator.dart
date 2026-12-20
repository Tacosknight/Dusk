import 'dart:math' as math;

import '../../../core/database/database.dart';
import '../../crises/domain/crisis_tags.dart';
import '../domain/medical_report_models.dart';

/// Calculateur pur des métriques médicales pour le rapport de consultation.
abstract final class MedicalReportCalculator {
  static String _dayKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')}';

  static final RegExp _tenDayOverusePattern = RegExp(
    r'triptan|ergot|cod[eé]in|tramadol|opio|morphin|oxycod|lamaline|izalgi',
    caseSensitive: false,
  );

  /// Seuil indicatif mensuel (ICHD-3) de jours de prise de traitement de crise.
  /// - 10 j/mois pour triptans, dérivés de l'ergot et opioïdes/associations.
  /// - 15 j/mois pour antalgiques simples et AINS.
  static int monthlyOveruseThresholdFor(String medicationName) {
    return _tenDayOverusePattern.hasMatch(medicationName) ? 10 : 15;
  }

  /// Calcule la fenêtre inclusive `[start, end]` pour une période (`30` ou `90` jours).
  static ({DateTime start, DateTime end}) periodBounds({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) {
    final DateTime ref = referenceDate ?? DateTime.now();
    final DateTime end = DateTime(ref.year, ref.month, ref.day, 23, 59, 59, 999);
    final DateTime startDay = DateTime(ref.year, ref.month, ref.day)
        .subtract(Duration(days: period.days - 1));
    return (start: startDay, end: end);
  }

  /// Agrège toutes les métriques obligatoires du rapport PDF 1 page.
  static MedicalReportData compute({
    required DateTime periodStart,
    required DateTime periodEnd,
    required List<CrisisWithMedications> crises,
    required List<Medication> activePreventiveMedications,
    required List<MedicationLogWithMedication> logsInPeriod,
  }) {
    final DateTime startDay =
        DateTime(periodStart.year, periodStart.month, periodStart.day);
    final DateTime endDay =
        DateTime(periodEnd.year, periodEnd.month, periodEnd.day);
    final int periodDays = math.max(1, endDay.difference(startDay).inDays + 1);

    // 1. Filtrer & trier les crises par startedAt DESC (garantie chronologique).
    final List<CrisisWithMedications> sortedCrises = crises
        .where(
          (CrisisWithMedications c) =>
              !c.crisis.startedAt.isBefore(periodStart) &&
              !c.crisis.startedAt.isAfter(periodEnd),
        )
        .toList(growable: false)
      ..sort((CrisisWithMedications a, CrisisWithMedications b) {
        final int cmp = b.crisis.startedAt.compareTo(a.crisis.startedAt);
        if (cmp != 0) {
          return cmp;
        }
        return b.crisis.id.compareTo(a.crisis.id);
      });

    final Set<String> distinctCrisisDays = <String>{};
    final Map<String, int> tagCounts = <String, int>{};
    int severitySum = 0;
    int severityCount = 0;
    int durationMinutesSum = 0;
    int durationCount = 0;

    final List<CrisisReportRow> crisisRows = <CrisisReportRow>[];
    for (final CrisisWithMedications item in sortedCrises) {
      distinctCrisisDays.add(_dayKey(item.crisis.startedAt));
      for (final String tag in CrisisTags.parse(item.crisis.note).tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }

      final int? sev = item.crisis.severity;
      if (sev != null) {
        severitySum += sev;
        severityCount++;
      }

      final Duration? dur = item.duration;
      if (dur != null) {
        durationMinutesSum += dur.inMinutes;
        durationCount++;
      }

      final String treatments = item.medications.isEmpty
          ? 'Aucun'
          : item.medications.map((CrisisMedicationDetail detail) {
              final String label = detail.medication.dosageLabel.isEmpty
                  ? detail.medication.name
                  : '${detail.medication.name} ${detail.medication.dosageLabel}';
              return label;
            }).join(', ');

      crisisRows.add(
        CrisisReportRow(
          startedAt: item.crisis.startedAt,
          duration: dur,
          severity: sev,
          treatmentsSummary: treatments,
          note: item.crisis.note,
          isDraft: item.crisis.isDraft,
        ),
      );
    }

    final double? averageSeverity =
        severityCount == 0 ? null : severitySum / severityCount;
    final Duration? averageDuration = durationCount == 0
        ? null
        : Duration(minutes: (durationMinutesSum / durationCount).round());

    // 2. Traitements de crise (acute / PRN) : jours distincts par molécule.
    final Map<int, _AcuteAccumulator> acuteAcc = <int, _AcuteAccumulator>{};
    final Map<int, int> preventiveTakenByMedId = <int, int>{};
    final Map<int, DateTime> earliestPreventiveLogByMedId = <int, DateTime>{};

    for (final MedicationLogWithMedication entry in logsInPeriod) {
      if (entry.log.takenAt.isBefore(periodStart) ||
          entry.log.takenAt.isAfter(periodEnd)) {
        continue;
      }
      if (entry.medication.type == MedicationType.acute) {
        final _AcuteAccumulator acc = acuteAcc.putIfAbsent(
          entry.medication.id,
          () => _AcuteAccumulator(entry.medication),
        );
        acc.distinctDays.add(_dayKey(entry.log.takenAt));
        acc.totalIntakes++;
        acc.totalUnits = StockCalculator.roundStock(
          acc.totalUnits + entry.log.dosageTaken,
        );
      } else {
        preventiveTakenByMedId[entry.medication.id] =
            (preventiveTakenByMedId[entry.medication.id] ?? 0) + 1;
        final DateTime logDay = DateTime(
          entry.log.takenAt.year,
          entry.log.takenAt.month,
          entry.log.takenAt.day,
        );
        final DateTime? currentEarliest =
            earliestPreventiveLogByMedId[entry.medication.id];
        if (currentEarliest == null || logDay.isBefore(currentEarliest)) {
          earliestPreventiveLogByMedId[entry.medication.id] = logDay;
        }
      }
    }

    final List<AcuteMedicationUsageSummary> acuteSummaries = acuteAcc.values
        .map(
          (_AcuteAccumulator acc) {
            final int monthlyThreshold =
                monthlyOveruseThresholdFor(acc.medication.name);
            final int scaledThreshold = math.max(
              1,
              ((monthlyThreshold * periodDays) / 30).round(),
            );
            return AcuteMedicationUsageSummary(
              medicationId: acc.medication.id,
              name: acc.medication.name,
              dosageLabel: acc.medication.dosageLabel,
              unitLabel: acc.medication.unitLabel,
              distinctTreatmentDays: acc.distinctDays.length,
              totalIntakes: acc.totalIntakes,
              totalUnitsTaken: acc.totalUnits,
              monthlyOveruseThreshold: monthlyThreshold,
              periodOveruseThreshold: scaledThreshold,
            );
          },
        )
        .toList(growable: false)
      ..sort((AcuteMedicationUsageSummary a, AcuteMedicationUsageSummary b) {
        final int daysCmp =
            b.distinctTreatmentDays.compareTo(a.distinctTreatmentDays);
        if (daysCmp != 0) {
          return daysCmp;
        }
        return a.name.compareTo(b.name);
      });

    // 3. Observance des traitements de fond (%).
    final List<PreventiveAdherenceSummary> preventiveSummaries =
        <PreventiveAdherenceSummary>[];
    int totalPreventiveTaken = 0;
    int totalPreventiveExpected = 0;

    for (final Medication med in activePreventiveMedications) {
      if (med.type != MedicationType.preventive || !med.isActive) {
        continue;
      }
      final DateTime medCreatedDay = DateTime(
        med.createdAt.year,
        med.createdAt.month,
        med.createdAt.day,
      );
      final DateTime? earliestLogDay = earliestPreventiveLogByMedId[med.id];
      final DateTime rawStartDay =
          earliestLogDay != null && earliestLogDay.isBefore(medCreatedDay)
              ? earliestLogDay
              : medCreatedDay;
      final DateTime effectiveStartDay =
          rawStartDay.isAfter(startDay) ? rawStartDay : startDay;
      final int effectiveDays = effectiveStartDay.isAfter(endDay)
          ? 0
          : math.max(1, endDay.difference(effectiveStartDay).inDays + 1);
      final int expectedPerDay =
          med.reminderTimes.isEmpty ? 1 : med.reminderTimes.length;
      final int expectedDoses = effectiveDays * expectedPerDay;
      final int takenDoses = preventiveTakenByMedId[med.id] ?? 0;
      final double adherence = expectedDoses == 0
          ? 0.0
          : math.min(100.0, (takenDoses / expectedDoses) * 100.0);

      totalPreventiveTaken += math.min(takenDoses, expectedDoses);
      totalPreventiveExpected += expectedDoses;

      preventiveSummaries.add(
        PreventiveAdherenceSummary(
          medicationId: med.id,
          name: med.name,
          dosageLabel: med.dosageLabel,
          takenDoses: takenDoses,
          expectedDoses: expectedDoses,
          adherencePercent: adherence,
        ),
      );
    }

    final double? overallAdherence = totalPreventiveExpected == 0
        ? null
        : math.min(
            100.0,
            (totalPreventiveTaken / totalPreventiveExpected) * 100.0,
          );

    final List<({String tag, int count})> topTags = tagCounts.entries
        .map((MapEntry<String, int> e) => (tag: e.key, count: e.value))
        .toList(growable: false)
      ..sort((({String tag, int count}) a, ({String tag, int count}) b) {
        final int countCmp = b.count.compareTo(a.count);
        if (countCmp != 0) {
          return countCmp;
        }
        return a.tag.compareTo(b.tag);
      });

    return MedicalReportData(
      periodStart: periodStart,
      periodEnd: periodEnd,
      periodDays: periodDays,
      totalCrisisDays: distinctCrisisDays.length,
      totalCrisesCount: sortedCrises.length,
      averageSeverity: averageSeverity,
      averageDuration: averageDuration,
      acuteUsageSummaries: List<AcuteMedicationUsageSummary>.unmodifiable(
        acuteSummaries,
      ),
      preventiveAdherenceSummaries:
          List<PreventiveAdherenceSummary>.unmodifiable(preventiveSummaries),
      overallPreventiveAdherencePercent: overallAdherence,
      crisisRows: List<CrisisReportRow>.unmodifiable(crisisRows),
      topTags: List<({String tag, int count})>.unmodifiable(topTags.take(5)),
    );
  }
}

class _AcuteAccumulator {
  _AcuteAccumulator(this.medication);

  final Medication medication;
  final Set<String> distinctDays = <String>{};
  int totalIntakes = 0;
  double totalUnits = 0.0;
}
