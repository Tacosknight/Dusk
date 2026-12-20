/// Séparation métier stricte entre traitement de fond et traitement de crise.
enum MedicationType {
  /// Traitement de fond planifié.
  /// Une prise validée ne doit JAMAIS créer d'événement dans `crisis_events`.
  preventive,

  /// Traitement de crise / PRN (si besoin).
  /// Peut être rattaché à un `CrisisEvent` via `crisis_medications`.
  acute,
}
