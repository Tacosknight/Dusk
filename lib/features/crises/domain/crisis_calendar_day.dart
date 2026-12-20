import '../../../core/database/database.dart';

/// Synthèse journalière pour l'écran calendrier Historique.
class CrisisCalendarDay {
  const CrisisCalendarDay({
    required this.date,
    required this.crises,
    required this.preventiveTakenCount,
    required this.preventiveExpectedCount,
  });

  final DateTime date;
  final List<CrisisEvent> crises;
  final int preventiveTakenCount;
  final int preventiveExpectedCount;

  bool get hasCrisis => crises.isNotEmpty;

  /// Intensité maximale relevée sur la journée (en excluant les valeurs nulles).
  int? get maxSeverity {
    int? maxVal;
    for (final CrisisEvent crisis in crises) {
      final int? sev = crisis.severity;
      if (sev != null && (maxVal == null || sev > maxVal)) {
        maxVal = sev;
      }
    }
    return maxVal;
  }

  bool get allPreventiveTaken =>
      preventiveExpectedCount > 0 &&
      preventiveTakenCount >= preventiveExpectedCount;
}
