import '../../../core/database/database.dart';

/// Élément de la checklist quotidienne de traitement de fond (écran Accueil).
class DailyPreventiveItem {
  const DailyPreventiveItem({
    required this.medication,
    required this.scheduledSlot,
    required this.log,
  });

  final Medication medication;

  /// Créneau horaire planifié (ex: `"08:00"`), ou `null` si sans horaire fixe.
  final String? scheduledSlot;

  /// Prise validée correspondante pour la journée, permettant un Undo direct.
  final MedicationLog? log;

  bool get isTaken => log != null;
}
