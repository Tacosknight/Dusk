/// Période couverte par le rapport médical PDF (100 % gratuit).
enum ReportPeriod {
  days30(days: 30, label: '30 jours'),
  days90(days: 90, label: '90 jours');

  const ReportPeriod({
    required this.days,
    required this.label,
  });

  final int days;
  final String label;
}

/// Récapitulatif par molécule des traitements de crise (PRN) pris sur la période.
///
/// `distinctTreatmentDays` est l'indicateur clé utilisé par les neurologues pour
/// repérer un risque de céphalée par abus médicamenteux (MOH).
class AcuteMedicationUsageSummary {
  const AcuteMedicationUsageSummary({
    required this.medicationId,
    required this.name,
    required this.dosageLabel,
    required this.unitLabel,
    required this.distinctTreatmentDays,
    required this.totalIntakes,
    required this.totalUnitsTaken,
    this.monthlyOveruseThreshold = 15,
    this.periodOveruseThreshold = 15,
  });

  final int medicationId;
  final String name;
  final String dosageLabel;
  final String unitLabel;
  final int distinctTreatmentDays;
  final int totalIntakes;
  final double totalUnitsTaken;

  /// Seuil indicatif mensuel (ICHD-3) : 10 j/mois (triptan, ergot, opioïde)
  /// ou 15 j/mois (antalgique simple / AINS).
  final int monthlyOveruseThreshold;

  /// Seuil indicatif ramené à la durée de la période analysée (30 j / 90 j).
  final int periodOveruseThreshold;

  /// Vrai si le nombre de jours de prise atteint ou dépasse le seuil indicatif.
  bool get isOveruseRisk => distinctTreatmentDays >= periodOveruseThreshold;

  String get displayName =>
      dosageLabel.isEmpty ? name : '$name $dosageLabel';
}

/// Taux d'observance d'un traitement de fond sur la période analysée.
class PreventiveAdherenceSummary {
  const PreventiveAdherenceSummary({
    required this.medicationId,
    required this.name,
    required this.dosageLabel,
    required this.takenDoses,
    required this.expectedDoses,
    required this.adherencePercent,
  });

  final int medicationId;
  final String name;
  final String dosageLabel;
  final int takenDoses;
  final int expectedDoses;
  final double adherencePercent;

  String get displayName =>
      dosageLabel.isEmpty ? name : '$name $dosageLabel';
}

/// Ligne condensée du tableau chronologique des crises dans le PDF.
class CrisisReportRow {
  const CrisisReportRow({
    required this.startedAt,
    required this.duration,
    required this.severity,
    required this.treatmentsSummary,
    required this.note,
    required this.isDraft,
  });

  final DateTime startedAt;
  final Duration? duration;
  final int? severity;
  final String treatmentsSummary;
  final String? note;
  final bool isDraft;
}

/// Données complètes et vérifiables injectées dans le générateur PDF 1 page.
class MedicalReportData {
  const MedicalReportData({
    required this.periodStart,
    required this.periodEnd,
    required this.periodDays,
    required this.totalCrisisDays,
    required this.totalCrisesCount,
    required this.averageSeverity,
    required this.averageDuration,
    required this.acuteUsageSummaries,
    required this.preventiveAdherenceSummaries,
    required this.overallPreventiveAdherencePercent,
    required this.crisisRows,
    this.topTags = const <({String tag, int count})>[],
  });

  final DateTime periodStart;
  final DateTime periodEnd;
  final int periodDays;

  /// Nombre total de jours calendaires distincts avec au moins une crise.
  final int totalCrisisDays;

  /// Nombre total d'épisodes de crise enregistrés sur la période.
  final int totalCrisesCount;

  /// Intensité moyenne (1..10), excluant strictement les valeurs nulles.
  final double? averageSeverity;

  /// Durée moyenne des crises terminées (`endedAt != null`).
  final Duration? averageDuration;

  /// Tableau récapitulatif des traitements de crise pris par molécule.
  final List<AcuteMedicationUsageSummary> acuteUsageSummaries;

  /// Observance détaillée par traitement de fond actif.
  final List<PreventiveAdherenceSummary> preventiveAdherenceSummaries;

  /// Taux d'observance global (%) des traitements de fond (null si aucun fond).
  final double? overallPreventiveAdherencePercent;

  /// Liste chronologique condensée (`startedAt DESC`).
  final List<CrisisReportRow> crisisRows;

  /// Tags de déclencheurs / symptômes les plus fréquents sur la période.
  final List<({String tag, int count})> topTags;

  /// Traitements de crise atteignant le seuil indicatif de surconsommation.
  List<AcuteMedicationUsageSummary> get overuseAlerts => acuteUsageSummaries
      .where((AcuteMedicationUsageSummary s) => s.isOveruseRisk)
      .toList(growable: false);

  /// Vrai si au moins un traitement de crise atteint le seuil MOH.
  bool get hasOveruseAlert =>
      acuteUsageSummaries.any((AcuteMedicationUsageSummary s) => s.isOveruseRisk);
}
