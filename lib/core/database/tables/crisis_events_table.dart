import 'package:drift/drift.dart';

/// Événements de crise (migraines / douleurs chroniques).
///
/// Toujours trier les requêtes par `startedAt DESC` (jamais par `id` ou
/// `createdAt`) pour préserver la chronologie lors des ajouts rétroactifs (backfill).
@TableIndex(name: 'idx_crisis_events_started_at', columns: {#startedAt})
class CrisisEvents extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Date/heure réelle de début de crise (clé de tri chronologique principale).
  DateTimeColumn get startedAt => dateTime()();

  /// Date/heure de fin optionnelle (null si crise en cours ou brouillon 1-Tap).
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// Intensité de la douleur (1..10). Null pour un brouillon 1-Tap.
  IntColumn get severity => integer().nullable()();

  /// Vrai pour une crise déclarée en 1-Tap pas encore complétée.
  BoolColumn get isDraft => boolean().withDefault(const Constant(true))();

  /// Note libre (déclencheur, symptôme, aura, contexte).
  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (severity IS NULL OR (severity >= 1 AND severity <= 10))',
        'CHECK (ended_at IS NULL OR ended_at >= started_at)',
      ];
}
