import 'package:drift/drift.dart';

import '../converters/reminder_times_converter.dart';
import '../enums.dart';

/// Référentiel des médicaments (traitements de fond et traitements de crise / PRN).
@TableIndex(name: 'idx_medications_type_active', columns: {#type, #isActive})
class Medications extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Libellé de dosage affiché à l'utilisateur (ex: "40 mg", "50 mg").
  TextColumn get dosageLabel => text().withDefault(const Constant(''))();

  /// `preventive` (traitement de fond) ou `acute` (traitement de crise / PRN).
  TextColumn get type => textEnum<MedicationType>()();

  /// Dose par défaut décrémentée lors d'une prise (gère les demi-comprimés : 0.5).
  RealColumn get defaultDose => real().withDefault(const Constant(1.0))();

  /// Unité lisible (ex: "comprimé", "gélule", "sachet").
  TextColumn get unitLabel => text().withDefault(const Constant('comprimé'))();

  /// Stock actuel en décimal pour prendre en charge les demi-comprimés (0.5).
  RealColumn get currentStock => real()();

  /// Taille d'une boîte neuve (jauge de stock UI & suggestion de recharge).
  RealColumn get initialBoxSize => real().nullable()();

  /// Seuil entier de déclenchement de l'alerte de renouvellement.
  IntColumn get refillThreshold => integer().withDefault(const Constant(5))();

  /// Garantit qu'une seule notification locale de stock bas est émise par passage
  /// sous le seuil (réinitialisé lors d'une recharge ou d'un undo remontant au-dessus).
  BoolColumn get lowStockAlertSent =>
      boolean().withDefault(const Constant(false))();

  /// Liste JSON des créneaux de rappel "HH:mm" (ex: `["08:00", "20:00"]`).
  TextColumn get reminderTimes => text()
      .withDefault(const Constant('[]'))
      .map(const ReminderTimesConverter())();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (current_stock >= 0)',
        'CHECK (default_dose > 0)',
        'CHECK (refill_threshold >= 0)',
      ];
}
