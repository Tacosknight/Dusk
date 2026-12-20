import 'enums.dart';

/// Hiérarchie d'exceptions métier levées par la couche base de données Dusk.
sealed class DuskDatabaseException implements Exception {
  const DuskDatabaseException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Levée lorsqu'un médicament référencé est introuvable.
final class MedicationNotFoundException extends DuskDatabaseException {
  const MedicationNotFoundException(this.medicationId)
      : super('Médicament introuvable (id: $medicationId).');

  final int medicationId;
}

/// Levée lorsqu'une crise référencée est introuvable.
final class CrisisEventNotFoundException extends DuskDatabaseException {
  const CrisisEventNotFoundException(this.crisisId)
      : super('Événement de crise introuvable (id: $crisisId).');

  final int crisisId;
}

/// Levée en cas d'incompatibilité de type (ex: rattacher un fond à une crise).
final class MedicationTypeMismatchException extends DuskDatabaseException {
  MedicationTypeMismatchException({
    required this.expected,
    required this.actual,
    required this.operation,
  }) : super(
          'Type de médicament invalide pour "$operation" : '
          'attendu ${expected.name}, reçu ${actual.name}.',
        );

  final MedicationType expected;
  final MedicationType actual;
  final String operation;
}

/// Levée lorsqu'une dose ou un montant de recharge n'est pas strictement positif.
final class InvalidDosageException extends DuskDatabaseException {
  const InvalidDosageException(this.dosage)
      : super('La dose ou quantité doit être strictement positive (reçu: $dosage).');

  final double dosage;
}

/// Levée lorsqu'une fin de crise est antérieure à son début.
final class InvalidCrisisIntervalException extends DuskDatabaseException {
  const InvalidCrisisIntervalException({
    required this.startedAt,
    required this.endedAt,
  }) : super(
          'Intervalle de crise invalide : '
          'endedAt ($endedAt) ne peut pas précéder startedAt ($startedAt).',
        );

  final DateTime startedAt;
  final DateTime endedAt;
}

/// Levée lorsque l'intensité de la douleur est hors de l'échelle [1..10].
final class InvalidSeverityException extends DuskDatabaseException {
  const InvalidSeverityException(this.severity)
      : super('Intensité invalide : attendu entre 1 et 10 (reçu: $severity).');

  final int severity;
}
