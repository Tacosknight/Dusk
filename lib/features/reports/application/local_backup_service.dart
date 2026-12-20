import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/database.dart';

/// Exception levée lorsqu'un fichier de sauvegarde JSON est invalide ou
/// incompatible avant toute modification de la base locale.
final class BackupValidationException implements Exception {
  const BackupValidationException(this.message);

  final String message;

  @override
  String toString() => 'BackupValidationException: $message';
}

/// Résumé retourné après une restauration atomique réussie.
class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.schemaVersion,
    required this.medicationsCount,
    required this.medicationLogsCount,
    required this.crisisEventsCount,
    required this.crisisMedicationsCount,
  });

  final int schemaVersion;
  final int medicationsCount;
  final int medicationLogsCount;
  final int crisisEventsCount;
  final int crisisMedicationsCount;
}

/// Payload JSON validé en mémoire avant écriture dans SQLite.
class ValidatedBackupPayload {
  const ValidatedBackupPayload({
    required this.schemaVersion,
    required this.exportedAt,
    required this.medications,
    required this.medicationLogs,
    required this.crisisEvents,
    required this.crisisMedications,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final List<MedicationsCompanion> medications;
  final List<MedicationLogsCompanion> medicationLogs;
  final List<CrisisEventsCompanion> crisisEvents;
  final List<CrisisMedicationsCompanion> crisisMedications;
}

/// Service local d'export et de restauration complète de la base Drift en JSON
/// versionné (`schemaVersion: 1`) avec validation stricte avant écrasement.
class LocalBackupService {
  const LocalBackupService(this._db);

  static const int currentSchemaVersion = 1;
  static const String appIdentifier = 'dusk';

  final AppDatabase _db;

  /// Exporte l'intégralité des 4 tables Drift vers une chaîne JSON formatée.
  Future<String> exportToJsonString({DateTime? exportedAt}) async {
    final Map<String, Object?> payload = await _db.transaction(() async {
      final List<Medication> meds = await _db.select(_db.medications).get();
      final List<MedicationLog> logs =
          await _db.select(_db.medicationLogs).get();
      final List<CrisisEvent> crises = await _db.select(_db.crisisEvents).get();
      final List<CrisisMedication> links =
          await _db.select(_db.crisisMedications).get();

      return <String, Object?>{
        'app': appIdentifier,
        'schemaVersion': currentSchemaVersion,
        'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'data': <String, Object?>{
          'medications': meds.map(_medicationToJson).toList(growable: false),
          'medicationLogs': logs.map(_logToJson).toList(growable: false),
          'crisisEvents': crises.map(_crisisToJson).toList(growable: false),
          'crisisMedications':
              links.map(_crisisMedicationToJson).toList(growable: false),
        },
      };
    });

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Valide le schéma, les types, les contraintes métier et l'intégrité
  /// référentielle d'un backup JSON sans toucher à la base de données.
  ValidatedBackupPayload validateBackupJson(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw BackupValidationException('JSON malformé : ${e.message}');
    }

    if (decoded is! Map<String, Object?>) {
      throw const BackupValidationException(
        'La racine du backup doit être un objet JSON.',
      );
    }

    final Object? versionRaw = decoded['schemaVersion'];
    if (versionRaw is! int) {
      throw const BackupValidationException(
        'Champ obligatoire "schemaVersion" manquant ou invalide.',
      );
    }
    if (versionRaw != currentSchemaVersion) {
      throw BackupValidationException(
        'Version de schéma non supportée : $versionRaw '
        '(attendu : $currentSchemaVersion).',
      );
    }

    final DateTime exportedAt = _requireDateTime(decoded, 'exportedAt');
    final Object? dataRaw = decoded['data'];
    if (dataRaw is! Map<String, Object?>) {
      throw const BackupValidationException(
        'Champ obligatoire "data" manquant ou invalide.',
      );
    }

    final List<Object?> medsRaw = _requireList(dataRaw, 'medications');
    final List<Object?> logsRaw = _requireList(dataRaw, 'medicationLogs');
    final List<Object?> crisesRaw = _requireList(dataRaw, 'crisisEvents');
    final List<Object?> linksRaw = _requireList(dataRaw, 'crisisMedications');

    final Set<int> medIds = <int>{};
    final List<MedicationsCompanion> meds = <MedicationsCompanion>[];
    for (int i = 0; i < medsRaw.length; i++) {
      final Map<String, Object?> row = _requireObject(medsRaw[i], 'medications[$i]');
      final int id = _requireInt(row, 'id', 'medications[$i]');
      if (!medIds.add(id)) {
        throw BackupValidationException('ID médicament dupliqué : $id');
      }
      meds.add(_parseMedication(row, id, 'medications[$i]'));
    }

    final Set<int> crisisIds = <int>{};
    final List<CrisisEventsCompanion> crises = <CrisisEventsCompanion>[];
    for (int i = 0; i < crisesRaw.length; i++) {
      final Map<String, Object?> row =
          _requireObject(crisesRaw[i], 'crisisEvents[$i]');
      final int id = _requireInt(row, 'id', 'crisisEvents[$i]');
      if (!crisisIds.add(id)) {
        throw BackupValidationException('ID crise dupliqué : $id');
      }
      crises.add(_parseCrisis(row, id, 'crisisEvents[$i]'));
    }

    final Set<int> logIds = <int>{};
    final List<MedicationLogsCompanion> logs = <MedicationLogsCompanion>[];
    for (int i = 0; i < logsRaw.length; i++) {
      final Map<String, Object?> row =
          _requireObject(logsRaw[i], 'medicationLogs[$i]');
      final int id = _requireInt(row, 'id', 'medicationLogs[$i]');
      if (!logIds.add(id)) {
        throw BackupValidationException('ID log dupliqué : $id');
      }
      final int medicationId =
          _requireInt(row, 'medicationId', 'medicationLogs[$i]');
      if (!medIds.contains(medicationId)) {
        throw BackupValidationException(
          'medicationLogs[$i] référence un medicationId inexistant ($medicationId).',
        );
      }
      logs.add(_parseLog(row, id, medicationId, 'medicationLogs[$i]'));
    }

    final Set<int> linkIds = <int>{};
    final List<CrisisMedicationsCompanion> links =
        <CrisisMedicationsCompanion>[];
    for (int i = 0; i < linksRaw.length; i++) {
      final Map<String, Object?> row =
          _requireObject(linksRaw[i], 'crisisMedications[$i]');
      final int id = _requireInt(row, 'id', 'crisisMedications[$i]');
      if (!linkIds.add(id)) {
        throw BackupValidationException('ID crisisMedication dupliqué : $id');
      }
      final int crisisEventId =
          _requireInt(row, 'crisisEventId', 'crisisMedications[$i]');
      final int medicationId =
          _requireInt(row, 'medicationId', 'crisisMedications[$i]');
      final int? medicationLogId =
          _optionalInt(row, 'medicationLogId', 'crisisMedications[$i]');

      if (!crisisIds.contains(crisisEventId)) {
        throw BackupValidationException(
          'crisisMedications[$i] référence une crise inexistante ($crisisEventId).',
        );
      }
      if (!medIds.contains(medicationId)) {
        throw BackupValidationException(
          'crisisMedications[$i] référence un médicament inexistant ($medicationId).',
        );
      }
      if (medicationLogId != null && !logIds.contains(medicationLogId)) {
        throw BackupValidationException(
          'crisisMedications[$i] référence un log inexistant ($medicationLogId).',
        );
      }

      links.add(
        _parseCrisisMedication(
          row,
          id: id,
          crisisEventId: crisisEventId,
          medicationId: medicationId,
          medicationLogId: medicationLogId,
          path: 'crisisMedications[$i]',
        ),
      );
    }

    return ValidatedBackupPayload(
      schemaVersion: versionRaw,
      exportedAt: exportedAt,
      medications: List<MedicationsCompanion>.unmodifiable(meds),
      medicationLogs: List<MedicationLogsCompanion>.unmodifiable(logs),
      crisisEvents: List<CrisisEventsCompanion>.unmodifiable(crises),
      crisisMedications: List<CrisisMedicationsCompanion>.unmodifiable(links),
    );
  }

  /// Valide puis restaure intégralement la base dans une transaction atomique.
  ///
  /// En cas d'erreur de validation, aucune donnée existante n'est écrasée.
  Future<BackupRestoreSummary> restoreFromJsonString(String rawJson) async {
    final ValidatedBackupPayload payload = validateBackupJson(rawJson);

    await _db.transaction(() async {
      // Suppression en ordre inverse des clés étrangères.
      await _db.delete(_db.crisisMedications).go();
      await _db.delete(_db.medicationLogs).go();
      await _db.delete(_db.crisisEvents).go();
      await _db.delete(_db.medications).go();

      // Réinsertion en ordre des clés étrangères en préservant les IDs.
      await _db.batch((Batch batch) {
        batch.insertAll(_db.medications, payload.medications);
        batch.insertAll(_db.crisisEvents, payload.crisisEvents);
        batch.insertAll(_db.medicationLogs, payload.medicationLogs);
        batch.insertAll(_db.crisisMedications, payload.crisisMedications);
      });
    });

    return BackupRestoreSummary(
      schemaVersion: payload.schemaVersion,
      medicationsCount: payload.medications.length,
      medicationLogsCount: payload.medicationLogs.length,
      crisisEventsCount: payload.crisisEvents.length,
      crisisMedicationsCount: payload.crisisMedications.length,
    );
  }

  /// Supprime définitivement toutes les données locales dans une transaction
  /// atomique (en respectant l'ordre inverse des clés étrangères).
  Future<void> clearAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.crisisMedications).go();
      await _db.delete(_db.medicationLogs).go();
      await _db.delete(_db.crisisEvents).go();
      await _db.delete(_db.medications).go();
    });
  }

  // ---------------------------------------------------------------------------
  // Sérialisation
  // ---------------------------------------------------------------------------

  static Map<String, Object?> _medicationToJson(Medication m) {
    return <String, Object?>{
      'id': m.id,
      'name': m.name,
      'dosageLabel': m.dosageLabel,
      'type': m.type.name,
      'defaultDose': m.defaultDose,
      'unitLabel': m.unitLabel,
      'currentStock': m.currentStock,
      'initialBoxSize': m.initialBoxSize,
      'refillThreshold': m.refillThreshold,
      'lowStockAlertSent': m.lowStockAlertSent,
      'reminderTimes': m.reminderTimes,
      'reminderEnabled': m.reminderEnabled,
      'isActive': m.isActive,
      'createdAt': m.createdAt.toUtc().toIso8601String(),
      'updatedAt': m.updatedAt.toUtc().toIso8601String(),
    };
  }

  static Map<String, Object?> _logToJson(MedicationLog l) {
    return <String, Object?>{
      'id': l.id,
      'medicationId': l.medicationId,
      'takenAt': l.takenAt.toUtc().toIso8601String(),
      'scheduledSlot': l.scheduledSlot,
      'dosageTaken': l.dosageTaken,
      'stockDeducted': l.stockDeducted,
      'notes': l.notes,
      'createdAt': l.createdAt.toUtc().toIso8601String(),
    };
  }

  static Map<String, Object?> _crisisToJson(CrisisEvent c) {
    return <String, Object?>{
      'id': c.id,
      'startedAt': c.startedAt.toUtc().toIso8601String(),
      'endedAt': c.endedAt?.toUtc().toIso8601String(),
      'severity': c.severity,
      'isDraft': c.isDraft,
      'note': c.note,
      'createdAt': c.createdAt.toUtc().toIso8601String(),
      'updatedAt': c.updatedAt.toUtc().toIso8601String(),
    };
  }

  static Map<String, Object?> _crisisMedicationToJson(CrisisMedication cm) {
    return <String, Object?>{
      'id': cm.id,
      'crisisEventId': cm.crisisEventId,
      'medicationId': cm.medicationId,
      'medicationLogId': cm.medicationLogId,
      'dosageTaken': cm.dosageTaken,
      'takenAt': cm.takenAt.toUtc().toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Validation & parsing
  // ---------------------------------------------------------------------------

  static MedicationsCompanion _parseMedication(
    Map<String, Object?> row,
    int id,
    String path,
  ) {
    final String name = _requireString(row, 'name', path).trim();
    if (name.isEmpty) {
      throw BackupValidationException('$path.name ne peut pas être vide.');
    }
    final String typeName = _requireString(row, 'type', path);
    final MedicationType type = MedicationType.values.firstWhere(
      (MedicationType v) => v.name == typeName,
      orElse: () => throw BackupValidationException(
        '$path.type invalide : "$typeName".',
      ),
    );
    final double defaultDose = _requireDouble(row, 'defaultDose', path);
    if (defaultDose <= 0) {
      throw BackupValidationException('$path.defaultDose doit être > 0.');
    }
    final double currentStock = _requireDouble(row, 'currentStock', path);
    if (currentStock < 0) {
      throw BackupValidationException('$path.currentStock doit être >= 0.');
    }
    final int refillThreshold = _requireInt(row, 'refillThreshold', path);
    if (refillThreshold < 0) {
      throw BackupValidationException('$path.refillThreshold doit être >= 0.');
    }
    final List<Object?> rawTimes = _requireList(row, 'reminderTimes');
    final List<String> reminderTimes = rawTimes.map((Object? item) {
      if (item is! String) {
        throw BackupValidationException(
          '$path.reminderTimes doit contenir uniquement des chaînes.',
        );
      }
      return item;
    }).toList(growable: false);

    return MedicationsCompanion(
      id: Value<int>(id),
      name: Value<String>(name),
      dosageLabel: Value<String>(_optionalString(row, 'dosageLabel', path) ?? ''),
      type: Value<MedicationType>(type),
      defaultDose: Value<double>(defaultDose),
      unitLabel:
          Value<String>(_optionalString(row, 'unitLabel', path) ?? 'comprimé'),
      currentStock: Value<double>(currentStock),
      initialBoxSize: Value<double?>(_optionalDouble(row, 'initialBoxSize', path)),
      refillThreshold: Value<int>(refillThreshold),
      lowStockAlertSent: Value<bool>(_requireBool(row, 'lowStockAlertSent', path)),
      reminderTimes: Value<List<String>>(reminderTimes),
      reminderEnabled: Value<bool>(_requireBool(row, 'reminderEnabled', path)),
      isActive: Value<bool>(_requireBool(row, 'isActive', path)),
      createdAt: Value<DateTime>(_requireDateTime(row, 'createdAt', path)),
      updatedAt: Value<DateTime>(_requireDateTime(row, 'updatedAt', path)),
    );
  }

  static MedicationLogsCompanion _parseLog(
    Map<String, Object?> row,
    int id,
    int medicationId,
    String path,
  ) {
    final double dosageTaken = _requireDouble(row, 'dosageTaken', path);
    final double stockDeducted = _requireDouble(row, 'stockDeducted', path);
    if (dosageTaken <= 0 || stockDeducted < 0) {
      throw BackupValidationException(
        '$path : dosageTaken (>0) ou stockDeducted (>=0) invalide.',
      );
    }

    return MedicationLogsCompanion(
      id: Value<int>(id),
      medicationId: Value<int>(medicationId),
      takenAt: Value<DateTime>(_requireDateTime(row, 'takenAt', path)),
      scheduledSlot: Value<String?>(_optionalString(row, 'scheduledSlot', path)),
      dosageTaken: Value<double>(dosageTaken),
      stockDeducted: Value<double>(stockDeducted),
      notes: Value<String?>(_optionalString(row, 'notes', path)),
      createdAt: Value<DateTime>(_requireDateTime(row, 'createdAt', path)),
    );
  }

  static CrisisEventsCompanion _parseCrisis(
    Map<String, Object?> row,
    int id,
    String path,
  ) {
    final DateTime startedAt = _requireDateTime(row, 'startedAt', path);
    final DateTime? endedAt = _optionalDateTime(row, 'endedAt', path);
    if (endedAt != null && endedAt.isBefore(startedAt)) {
      throw BackupValidationException(
        '$path : endedAt ne peut pas précéder startedAt.',
      );
    }
    final int? severity = _optionalInt(row, 'severity', path);
    if (severity != null && (severity < 1 || severity > 10)) {
      throw BackupValidationException(
        '$path.severity doit être compris entre 1 et 10.',
      );
    }

    return CrisisEventsCompanion(
      id: Value<int>(id),
      startedAt: Value<DateTime>(startedAt),
      endedAt: Value<DateTime?>(endedAt),
      severity: Value<int?>(severity),
      isDraft: Value<bool>(_requireBool(row, 'isDraft', path)),
      note: Value<String?>(_optionalString(row, 'note', path)),
      createdAt: Value<DateTime>(_requireDateTime(row, 'createdAt', path)),
      updatedAt: Value<DateTime>(_requireDateTime(row, 'updatedAt', path)),
    );
  }

  static CrisisMedicationsCompanion _parseCrisisMedication(
    Map<String, Object?> row, {
    required int id,
    required int crisisEventId,
    required int medicationId,
    required int? medicationLogId,
    required String path,
  }) {
    final double dosageTaken = _requireDouble(row, 'dosageTaken', path);
    if (dosageTaken <= 0) {
      throw BackupValidationException('$path.dosageTaken doit être > 0.');
    }
    return CrisisMedicationsCompanion(
      id: Value<int>(id),
      crisisEventId: Value<int>(crisisEventId),
      medicationId: Value<int>(medicationId),
      medicationLogId: Value<int?>(medicationLogId),
      dosageTaken: Value<double>(dosageTaken),
      takenAt: Value<DateTime>(_requireDateTime(row, 'takenAt', path)),
    );
  }

  static List<Object?> _requireList(Map<String, Object?> map, String key) {
    final Object? value = map[key];
    if (value is! List<Object?>) {
      throw BackupValidationException('Liste obligatoire "$key" manquante.');
    }
    return value;
  }

  static Map<String, Object?> _requireObject(Object? value, String path) {
    if (value is! Map<String, Object?>) {
      throw BackupValidationException('$path doit être un objet JSON.');
    }
    return value;
  }

  static int _requireInt(Map<String, Object?> map, String key, String path) {
    final Object? value = map[key];
    if (value is! int) {
      throw BackupValidationException('$path.$key doit être un entier.');
    }
    return value;
  }

  static int? _optionalInt(Map<String, Object?> map, String key, String path) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! int) {
      throw BackupValidationException('$path.$key doit être un entier ou null.');
    }
    return value;
  }

  static double _requireDouble(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final Object? value = map[key];
    if (value is! num) {
      throw BackupValidationException('$path.$key doit être un nombre.');
    }
    return value.toDouble();
  }

  static double? _optionalDouble(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! num) {
      throw BackupValidationException('$path.$key doit être un nombre ou null.');
    }
    return value.toDouble();
  }

  static bool _requireBool(Map<String, Object?> map, String key, String path) {
    final Object? value = map[key];
    if (value is! bool) {
      throw BackupValidationException('$path.$key doit être un booléen.');
    }
    return value;
  }

  static String _requireString(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final Object? value = map[key];
    if (value is! String) {
      throw BackupValidationException('$path.$key doit être une chaîne.');
    }
    return value;
  }

  static String? _optionalString(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw BackupValidationException('$path.$key doit être une chaîne ou null.');
    }
    return value;
  }

  static DateTime _requireDateTime(
    Map<String, Object?> map,
    String key, [
    String path = 'root',
  ]) {
    final Object? value = map[key];
    if (value is! String) {
      throw BackupValidationException('$path.$key doit être une date ISO-8601.');
    }
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw BackupValidationException('$path.$key date ISO-8601 invalide : "$value".');
    }
    return parsed.toLocal();
  }

  static DateTime? _optionalDateTime(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final Object? value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw BackupValidationException(
        '$path.$key doit être une date ISO-8601 ou null.',
      );
    }
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw BackupValidationException('$path.$key date ISO-8601 invalide : "$value".');
    }
    return parsed.toLocal();
  }
}
