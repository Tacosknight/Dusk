// dart format width=80
// ignore_for_file: type=lint
part of 'app_database.dart';

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, Medication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _dosageLabelMeta =
      const VerificationMeta('dosageLabel');
  @override
  late final GeneratedColumn<String> dosageLabel = GeneratedColumn<String>(
      'dosage_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  late final GeneratedColumnWithTypeConverter<MedicationType, String> type =
      GeneratedColumn<String>('type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<MedicationType>($MedicationsTable.$convertertype);
  static const VerificationMeta _defaultDoseMeta =
      const VerificationMeta('defaultDose');
  @override
  late final GeneratedColumn<double> defaultDose = GeneratedColumn<double>(
      'default_dose', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _unitLabelMeta =
      const VerificationMeta('unitLabel');
  @override
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
      'unit_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('comprimé'));
  static const VerificationMeta _currentStockMeta =
      const VerificationMeta('currentStock');
  @override
  late final GeneratedColumn<double> currentStock = GeneratedColumn<double>(
      'current_stock', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _initialBoxSizeMeta =
      const VerificationMeta('initialBoxSize');
  @override
  late final GeneratedColumn<double> initialBoxSize = GeneratedColumn<double>(
      'initial_box_size', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _refillThresholdMeta =
      const VerificationMeta('refillThreshold');
  @override
  late final GeneratedColumn<int> refillThreshold = GeneratedColumn<int>(
      'refill_threshold', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(5));
  static const VerificationMeta _lowStockAlertSentMeta =
      const VerificationMeta('lowStockAlertSent');
  @override
  late final GeneratedColumn<bool> lowStockAlertSent = GeneratedColumn<bool>(
      'low_stock_alert_sent', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("low_stock_alert_sent" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
      reminderTimes = GeneratedColumn<String>(
              'reminder_times', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('[]'))
          .withConverter<List<String>>(
              $MedicationsTable.$converterreminderTimes);
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("reminder_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        dosageLabel,
        type,
        defaultDose,
        unitLabel,
        currentStock,
        initialBoxSize,
        refillThreshold,
        lowStockAlertSent,
        reminderTimes,
        reminderEnabled,
        isActive,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(Insertable<Medication> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dosage_label')) {
      context.handle(
          _dosageLabelMeta,
          dosageLabel.isAcceptableOrUnknown(
              data['dosage_label']!, _dosageLabelMeta));
    }
    if (data.containsKey('default_dose')) {
      context.handle(
          _defaultDoseMeta,
          defaultDose.isAcceptableOrUnknown(
              data['default_dose']!, _defaultDoseMeta));
    }
    if (data.containsKey('unit_label')) {
      context.handle(_unitLabelMeta,
          unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta));
    }
    if (data.containsKey('current_stock')) {
      context.handle(
          _currentStockMeta,
          currentStock.isAcceptableOrUnknown(
              data['current_stock']!, _currentStockMeta));
    } else if (isInserting) {
      context.missing(_currentStockMeta);
    }
    if (data.containsKey('initial_box_size')) {
      context.handle(
          _initialBoxSizeMeta,
          initialBoxSize.isAcceptableOrUnknown(
              data['initial_box_size']!, _initialBoxSizeMeta));
    }
    if (data.containsKey('refill_threshold')) {
      context.handle(
          _refillThresholdMeta,
          refillThreshold.isAcceptableOrUnknown(
              data['refill_threshold']!, _refillThresholdMeta));
    }
    if (data.containsKey('low_stock_alert_sent')) {
      context.handle(
          _lowStockAlertSentMeta,
          lowStockAlertSent.isAcceptableOrUnknown(
              data['low_stock_alert_sent']!, _lowStockAlertSentMeta));
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medication(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      dosageLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dosage_label'])!,
      type: $MedicationsTable.$convertertype.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      defaultDose: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}default_dose'])!,
      unitLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_label'])!,
      currentStock: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}current_stock'])!,
      initialBoxSize: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}initial_box_size']),
      refillThreshold: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}refill_threshold'])!,
      lowStockAlertSent: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}low_stock_alert_sent'])!,
      reminderTimes: $MedicationsTable.$converterreminderTimes.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}reminder_times'])!),
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}reminder_enabled'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MedicationType, String, String> $convertertype =
      const EnumNameConverter<MedicationType>(MedicationType.values);
  static TypeConverter<List<String>, String> $converterreminderTimes =
      const ReminderTimesConverter();
}

class Medication extends DataClass implements Insertable<Medication> {
  final int id;
  final String name;

  /// Libellé de dosage affiché à l'utilisateur (ex: "40 mg", "50 mg").
  final String dosageLabel;

  /// `preventive` (traitement de fond) ou `acute` (traitement de crise / PRN).
  final MedicationType type;

  /// Dose par défaut décrémentée lors d'une prise (gère les demi-comprimés : 0.5).
  final double defaultDose;

  /// Unité lisible (ex: "comprimé", "gélule", "sachet").
  final String unitLabel;

  /// Stock actuel en décimal pour prendre en charge les demi-comprimés (0.5).
  final double currentStock;

  /// Taille d'une boîte neuve (jauge de stock UI & suggestion de recharge).
  final double? initialBoxSize;

  /// Seuil entier de déclenchement de l'alerte de renouvellement.
  final int refillThreshold;

  /// Garantit qu'une seule notification locale de stock bas est émise par passage
  /// sous le seuil (réinitialisé lors d'une recharge ou d'un undo remontant au-dessus).
  final bool lowStockAlertSent;

  /// Liste JSON des créneaux de rappel "HH:mm" (ex: `["08:00", "20:00"]`).
  final List<String> reminderTimes;
  final bool reminderEnabled;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Medication(
      {required this.id,
      required this.name,
      required this.dosageLabel,
      required this.type,
      required this.defaultDose,
      required this.unitLabel,
      required this.currentStock,
      this.initialBoxSize,
      required this.refillThreshold,
      required this.lowStockAlertSent,
      required this.reminderTimes,
      required this.reminderEnabled,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['dosage_label'] = Variable<String>(dosageLabel);
    {
      map['type'] =
          Variable<String>($MedicationsTable.$convertertype.toSql(type));
    }
    map['default_dose'] = Variable<double>(defaultDose);
    map['unit_label'] = Variable<String>(unitLabel);
    map['current_stock'] = Variable<double>(currentStock);
    if (!nullToAbsent || initialBoxSize != null) {
      map['initial_box_size'] = Variable<double>(initialBoxSize);
    }
    map['refill_threshold'] = Variable<int>(refillThreshold);
    map['low_stock_alert_sent'] = Variable<bool>(lowStockAlertSent);
    {
      map['reminder_times'] = Variable<String>(
          $MedicationsTable.$converterreminderTimes.toSql(reminderTimes));
    }
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      name: Value(name),
      dosageLabel: Value(dosageLabel),
      type: Value(type),
      defaultDose: Value(defaultDose),
      unitLabel: Value(unitLabel),
      currentStock: Value(currentStock),
      initialBoxSize: initialBoxSize == null && nullToAbsent
          ? const Value.absent()
          : Value(initialBoxSize),
      refillThreshold: Value(refillThreshold),
      lowStockAlertSent: Value(lowStockAlertSent),
      reminderTimes: Value(reminderTimes),
      reminderEnabled: Value(reminderEnabled),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Medication.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medication(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dosageLabel: serializer.fromJson<String>(json['dosageLabel']),
      type: $MedicationsTable.$convertertype
          .fromJson(serializer.fromJson<String>(json['type'])),
      defaultDose: serializer.fromJson<double>(json['defaultDose']),
      unitLabel: serializer.fromJson<String>(json['unitLabel']),
      currentStock: serializer.fromJson<double>(json['currentStock']),
      initialBoxSize: serializer.fromJson<double?>(json['initialBoxSize']),
      refillThreshold: serializer.fromJson<int>(json['refillThreshold']),
      lowStockAlertSent: serializer.fromJson<bool>(json['lowStockAlertSent']),
      reminderTimes: serializer.fromJson<List<String>>(json['reminderTimes']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'dosageLabel': serializer.toJson<String>(dosageLabel),
      'type': serializer
          .toJson<String>($MedicationsTable.$convertertype.toJson(type)),
      'defaultDose': serializer.toJson<double>(defaultDose),
      'unitLabel': serializer.toJson<String>(unitLabel),
      'currentStock': serializer.toJson<double>(currentStock),
      'initialBoxSize': serializer.toJson<double?>(initialBoxSize),
      'refillThreshold': serializer.toJson<int>(refillThreshold),
      'lowStockAlertSent': serializer.toJson<bool>(lowStockAlertSent),
      'reminderTimes': serializer.toJson<List<String>>(reminderTimes),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Medication copyWith(
          {int? id,
          String? name,
          String? dosageLabel,
          MedicationType? type,
          double? defaultDose,
          String? unitLabel,
          double? currentStock,
          Value<double?> initialBoxSize = const Value.absent(),
          int? refillThreshold,
          bool? lowStockAlertSent,
          List<String>? reminderTimes,
          bool? reminderEnabled,
          bool? isActive,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Medication(
        id: id ?? this.id,
        name: name ?? this.name,
        dosageLabel: dosageLabel ?? this.dosageLabel,
        type: type ?? this.type,
        defaultDose: defaultDose ?? this.defaultDose,
        unitLabel: unitLabel ?? this.unitLabel,
        currentStock: currentStock ?? this.currentStock,
        initialBoxSize:
            initialBoxSize.present ? initialBoxSize.value : this.initialBoxSize,
        refillThreshold: refillThreshold ?? this.refillThreshold,
        lowStockAlertSent: lowStockAlertSent ?? this.lowStockAlertSent,
        reminderTimes: reminderTimes ?? this.reminderTimes,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Medication copyWithCompanion(MedicationsCompanion data) {
    return Medication(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dosageLabel:
          data.dosageLabel.present ? data.dosageLabel.value : this.dosageLabel,
      type: data.type.present ? data.type.value : this.type,
      defaultDose:
          data.defaultDose.present ? data.defaultDose.value : this.defaultDose,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      currentStock: data.currentStock.present
          ? data.currentStock.value
          : this.currentStock,
      initialBoxSize: data.initialBoxSize.present
          ? data.initialBoxSize.value
          : this.initialBoxSize,
      refillThreshold: data.refillThreshold.present
          ? data.refillThreshold.value
          : this.refillThreshold,
      lowStockAlertSent: data.lowStockAlertSent.present
          ? data.lowStockAlertSent.value
          : this.lowStockAlertSent,
      reminderTimes: data.reminderTimes.present
          ? data.reminderTimes.value
          : this.reminderTimes,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medication(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosageLabel: $dosageLabel, ')
          ..write('type: $type, ')
          ..write('defaultDose: $defaultDose, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('currentStock: $currentStock, ')
          ..write('initialBoxSize: $initialBoxSize, ')
          ..write('refillThreshold: $refillThreshold, ')
          ..write('lowStockAlertSent: $lowStockAlertSent, ')
          ..write('reminderTimes: $reminderTimes, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      dosageLabel,
      type,
      defaultDose,
      unitLabel,
      currentStock,
      initialBoxSize,
      refillThreshold,
      lowStockAlertSent,
      reminderTimes,
      reminderEnabled,
      isActive,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medication &&
          other.id == this.id &&
          other.name == this.name &&
          other.dosageLabel == this.dosageLabel &&
          other.type == this.type &&
          other.defaultDose == this.defaultDose &&
          other.unitLabel == this.unitLabel &&
          other.currentStock == this.currentStock &&
          other.initialBoxSize == this.initialBoxSize &&
          other.refillThreshold == this.refillThreshold &&
          other.lowStockAlertSent == this.lowStockAlertSent &&
          other.reminderTimes == this.reminderTimes &&
          other.reminderEnabled == this.reminderEnabled &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MedicationsCompanion extends UpdateCompanion<Medication> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> dosageLabel;
  final Value<MedicationType> type;
  final Value<double> defaultDose;
  final Value<String> unitLabel;
  final Value<double> currentStock;
  final Value<double?> initialBoxSize;
  final Value<int> refillThreshold;
  final Value<bool> lowStockAlertSent;
  final Value<List<String>> reminderTimes;
  final Value<bool> reminderEnabled;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dosageLabel = const Value.absent(),
    this.type = const Value.absent(),
    this.defaultDose = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.currentStock = const Value.absent(),
    this.initialBoxSize = const Value.absent(),
    this.refillThreshold = const Value.absent(),
    this.lowStockAlertSent = const Value.absent(),
    this.reminderTimes = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MedicationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.dosageLabel = const Value.absent(),
    required MedicationType type,
    this.defaultDose = const Value.absent(),
    this.unitLabel = const Value.absent(),
    required double currentStock,
    this.initialBoxSize = const Value.absent(),
    this.refillThreshold = const Value.absent(),
    this.lowStockAlertSent = const Value.absent(),
    this.reminderTimes = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        type = Value(type),
        currentStock = Value(currentStock);
  static Insertable<Medication> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? dosageLabel,
    Expression<String>? type,
    Expression<double>? defaultDose,
    Expression<String>? unitLabel,
    Expression<double>? currentStock,
    Expression<double>? initialBoxSize,
    Expression<int>? refillThreshold,
    Expression<bool>? lowStockAlertSent,
    Expression<String>? reminderTimes,
    Expression<bool>? reminderEnabled,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dosageLabel != null) 'dosage_label': dosageLabel,
      if (type != null) 'type': type,
      if (defaultDose != null) 'default_dose': defaultDose,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (currentStock != null) 'current_stock': currentStock,
      if (initialBoxSize != null) 'initial_box_size': initialBoxSize,
      if (refillThreshold != null) 'refill_threshold': refillThreshold,
      if (lowStockAlertSent != null) 'low_stock_alert_sent': lowStockAlertSent,
      if (reminderTimes != null) 'reminder_times': reminderTimes,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MedicationsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? dosageLabel,
      Value<MedicationType>? type,
      Value<double>? defaultDose,
      Value<String>? unitLabel,
      Value<double>? currentStock,
      Value<double?>? initialBoxSize,
      Value<int>? refillThreshold,
      Value<bool>? lowStockAlertSent,
      Value<List<String>>? reminderTimes,
      Value<bool>? reminderEnabled,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return MedicationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dosageLabel: dosageLabel ?? this.dosageLabel,
      type: type ?? this.type,
      defaultDose: defaultDose ?? this.defaultDose,
      unitLabel: unitLabel ?? this.unitLabel,
      currentStock: currentStock ?? this.currentStock,
      initialBoxSize: initialBoxSize ?? this.initialBoxSize,
      refillThreshold: refillThreshold ?? this.refillThreshold,
      lowStockAlertSent: lowStockAlertSent ?? this.lowStockAlertSent,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dosageLabel.present) {
      map['dosage_label'] = Variable<String>(dosageLabel.value);
    }
    if (type.present) {
      map['type'] =
          Variable<String>($MedicationsTable.$convertertype.toSql(type.value));
    }
    if (defaultDose.present) {
      map['default_dose'] = Variable<double>(defaultDose.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (currentStock.present) {
      map['current_stock'] = Variable<double>(currentStock.value);
    }
    if (initialBoxSize.present) {
      map['initial_box_size'] = Variable<double>(initialBoxSize.value);
    }
    if (refillThreshold.present) {
      map['refill_threshold'] = Variable<int>(refillThreshold.value);
    }
    if (lowStockAlertSent.present) {
      map['low_stock_alert_sent'] = Variable<bool>(lowStockAlertSent.value);
    }
    if (reminderTimes.present) {
      map['reminder_times'] = Variable<String>(
          $MedicationsTable.$converterreminderTimes.toSql(reminderTimes.value));
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosageLabel: $dosageLabel, ')
          ..write('type: $type, ')
          ..write('defaultDose: $defaultDose, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('currentStock: $currentStock, ')
          ..write('initialBoxSize: $initialBoxSize, ')
          ..write('refillThreshold: $refillThreshold, ')
          ..write('lowStockAlertSent: $lowStockAlertSent, ')
          ..write('reminderTimes: $reminderTimes, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MedicationLogsTable extends MedicationLogs
    with TableInfo<$MedicationLogsTable, MedicationLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _medicationIdMeta =
      const VerificationMeta('medicationId');
  @override
  late final GeneratedColumn<int> medicationId = GeneratedColumn<int>(
      'medication_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES medications (id) ON DELETE CASCADE'));
  static const VerificationMeta _takenAtMeta =
      const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
      'taken_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _scheduledSlotMeta =
      const VerificationMeta('scheduledSlot');
  @override
  late final GeneratedColumn<String> scheduledSlot = GeneratedColumn<String>(
      'scheduled_slot', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dosageTakenMeta =
      const VerificationMeta('dosageTaken');
  @override
  late final GeneratedColumn<double> dosageTaken = GeneratedColumn<double>(
      'dosage_taken', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _stockDeductedMeta =
      const VerificationMeta('stockDeducted');
  @override
  late final GeneratedColumn<double> stockDeducted = GeneratedColumn<double>(
      'stock_deducted', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        medicationId,
        takenAt,
        scheduledSlot,
        dosageTaken,
        stockDeducted,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_logs';
  @override
  VerificationContext validateIntegrity(Insertable<MedicationLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('medication_id')) {
      context.handle(
          _medicationIdMeta,
          medicationId.isAcceptableOrUnknown(
              data['medication_id']!, _medicationIdMeta));
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta,
          takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('scheduled_slot')) {
      context.handle(
          _scheduledSlotMeta,
          scheduledSlot.isAcceptableOrUnknown(
              data['scheduled_slot']!, _scheduledSlotMeta));
    }
    if (data.containsKey('dosage_taken')) {
      context.handle(
          _dosageTakenMeta,
          dosageTaken.isAcceptableOrUnknown(
              data['dosage_taken']!, _dosageTakenMeta));
    }
    if (data.containsKey('stock_deducted')) {
      context.handle(
          _stockDeductedMeta,
          stockDeducted.isAcceptableOrUnknown(
              data['stock_deducted']!, _stockDeductedMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      medicationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}medication_id'])!,
      takenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}taken_at'])!,
      scheduledSlot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scheduled_slot']),
      dosageTaken: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}dosage_taken'])!,
      stockDeducted: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}stock_deducted'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MedicationLogsTable createAlias(String alias) {
    return $MedicationLogsTable(attachedDatabase, alias);
  }
}

class MedicationLog extends DataClass implements Insertable<MedicationLog> {
  final int id;
  final int medicationId;

  /// Horodatage effectif de la prise (clé de tri et de calcul d'observance).
  final DateTime takenAt;

  /// Créneau planifié optionnel pour le fond (ex: "08:00", "20:00").
  final String? scheduledSlot;

  /// Dose déclarée par l'utilisateur (ex: 0.5, 1.0, 2.0).
  final double dosageTaken;

  /// Quantité réellement déduite du stock (<= dosageTaken en fin de boîte)
  /// afin de rendre tout Undo parfaitement réversible.
  final double stockDeducted;
  final String? notes;
  final DateTime createdAt;
  const MedicationLog(
      {required this.id,
      required this.medicationId,
      required this.takenAt,
      this.scheduledSlot,
      required this.dosageTaken,
      required this.stockDeducted,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['medication_id'] = Variable<int>(medicationId);
    map['taken_at'] = Variable<DateTime>(takenAt);
    if (!nullToAbsent || scheduledSlot != null) {
      map['scheduled_slot'] = Variable<String>(scheduledSlot);
    }
    map['dosage_taken'] = Variable<double>(dosageTaken);
    map['stock_deducted'] = Variable<double>(stockDeducted);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MedicationLogsCompanion toCompanion(bool nullToAbsent) {
    return MedicationLogsCompanion(
      id: Value(id),
      medicationId: Value(medicationId),
      takenAt: Value(takenAt),
      scheduledSlot: scheduledSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledSlot),
      dosageTaken: Value(dosageTaken),
      stockDeducted: Value(stockDeducted),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory MedicationLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationLog(
      id: serializer.fromJson<int>(json['id']),
      medicationId: serializer.fromJson<int>(json['medicationId']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      scheduledSlot: serializer.fromJson<String?>(json['scheduledSlot']),
      dosageTaken: serializer.fromJson<double>(json['dosageTaken']),
      stockDeducted: serializer.fromJson<double>(json['stockDeducted']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'medicationId': serializer.toJson<int>(medicationId),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'scheduledSlot': serializer.toJson<String?>(scheduledSlot),
      'dosageTaken': serializer.toJson<double>(dosageTaken),
      'stockDeducted': serializer.toJson<double>(stockDeducted),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MedicationLog copyWith(
          {int? id,
          int? medicationId,
          DateTime? takenAt,
          Value<String?> scheduledSlot = const Value.absent(),
          double? dosageTaken,
          double? stockDeducted,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      MedicationLog(
        id: id ?? this.id,
        medicationId: medicationId ?? this.medicationId,
        takenAt: takenAt ?? this.takenAt,
        scheduledSlot:
            scheduledSlot.present ? scheduledSlot.value : this.scheduledSlot,
        dosageTaken: dosageTaken ?? this.dosageTaken,
        stockDeducted: stockDeducted ?? this.stockDeducted,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  MedicationLog copyWithCompanion(MedicationLogsCompanion data) {
    return MedicationLog(
      id: data.id.present ? data.id.value : this.id,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      scheduledSlot: data.scheduledSlot.present
          ? data.scheduledSlot.value
          : this.scheduledSlot,
      dosageTaken:
          data.dosageTaken.present ? data.dosageTaken.value : this.dosageTaken,
      stockDeducted: data.stockDeducted.present
          ? data.stockDeducted.value
          : this.stockDeducted,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLog(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('takenAt: $takenAt, ')
          ..write('scheduledSlot: $scheduledSlot, ')
          ..write('dosageTaken: $dosageTaken, ')
          ..write('stockDeducted: $stockDeducted, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, medicationId, takenAt, scheduledSlot,
      dosageTaken, stockDeducted, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationLog &&
          other.id == this.id &&
          other.medicationId == this.medicationId &&
          other.takenAt == this.takenAt &&
          other.scheduledSlot == this.scheduledSlot &&
          other.dosageTaken == this.dosageTaken &&
          other.stockDeducted == this.stockDeducted &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class MedicationLogsCompanion extends UpdateCompanion<MedicationLog> {
  final Value<int> id;
  final Value<int> medicationId;
  final Value<DateTime> takenAt;
  final Value<String?> scheduledSlot;
  final Value<double> dosageTaken;
  final Value<double> stockDeducted;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const MedicationLogsCompanion({
    this.id = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.scheduledSlot = const Value.absent(),
    this.dosageTaken = const Value.absent(),
    this.stockDeducted = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MedicationLogsCompanion.insert({
    this.id = const Value.absent(),
    required int medicationId,
    required DateTime takenAt,
    this.scheduledSlot = const Value.absent(),
    this.dosageTaken = const Value.absent(),
    this.stockDeducted = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : medicationId = Value(medicationId),
        takenAt = Value(takenAt);
  static Insertable<MedicationLog> custom({
    Expression<int>? id,
    Expression<int>? medicationId,
    Expression<DateTime>? takenAt,
    Expression<String>? scheduledSlot,
    Expression<double>? dosageTaken,
    Expression<double>? stockDeducted,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicationId != null) 'medication_id': medicationId,
      if (takenAt != null) 'taken_at': takenAt,
      if (scheduledSlot != null) 'scheduled_slot': scheduledSlot,
      if (dosageTaken != null) 'dosage_taken': dosageTaken,
      if (stockDeducted != null) 'stock_deducted': stockDeducted,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MedicationLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? medicationId,
      Value<DateTime>? takenAt,
      Value<String?>? scheduledSlot,
      Value<double>? dosageTaken,
      Value<double>? stockDeducted,
      Value<String?>? notes,
      Value<DateTime>? createdAt}) {
    return MedicationLogsCompanion(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      takenAt: takenAt ?? this.takenAt,
      scheduledSlot: scheduledSlot ?? this.scheduledSlot,
      dosageTaken: dosageTaken ?? this.dosageTaken,
      stockDeducted: stockDeducted ?? this.stockDeducted,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<int>(medicationId.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (scheduledSlot.present) {
      map['scheduled_slot'] = Variable<String>(scheduledSlot.value);
    }
    if (dosageTaken.present) {
      map['dosage_taken'] = Variable<double>(dosageTaken.value);
    }
    if (stockDeducted.present) {
      map['stock_deducted'] = Variable<double>(stockDeducted.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLogsCompanion(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('takenAt: $takenAt, ')
          ..write('scheduledSlot: $scheduledSlot, ')
          ..write('dosageTaken: $dosageTaken, ')
          ..write('stockDeducted: $stockDeducted, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CrisisEventsTable extends CrisisEvents
    with TableInfo<$CrisisEventsTable, CrisisEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CrisisEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endedAtMeta =
      const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
      'ended_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _severityMeta =
      const VerificationMeta('severity');
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
      'severity', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isDraftMeta =
      const VerificationMeta('isDraft');
  @override
  late final GeneratedColumn<bool> isDraft = GeneratedColumn<bool>(
      'is_draft', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_draft" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, startedAt, endedAt, severity, isDraft, note, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'crisis_events';
  @override
  VerificationContext validateIntegrity(Insertable<CrisisEvent> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta,
          endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('severity')) {
      context.handle(_severityMeta,
          severity.isAcceptableOrUnknown(data['severity']!, _severityMeta));
    }
    if (data.containsKey('is_draft')) {
      context.handle(_isDraftMeta,
          isDraft.isAcceptableOrUnknown(data['is_draft']!, _isDraftMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CrisisEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CrisisEvent(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}ended_at']),
      severity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}severity']),
      isDraft: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_draft'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CrisisEventsTable createAlias(String alias) {
    return $CrisisEventsTable(attachedDatabase, alias);
  }
}

class CrisisEvent extends DataClass implements Insertable<CrisisEvent> {
  final int id;

  /// Date/heure réelle de début de crise (clé de tri chronologique principale).
  final DateTime startedAt;

  /// Date/heure de fin optionnelle (null si crise en cours ou brouillon 1-Tap).
  final DateTime? endedAt;

  /// Intensité de la douleur (1..10). Null pour un brouillon 1-Tap.
  final int? severity;

  /// Vrai pour une crise déclarée en 1-Tap pas encore complétée.
  final bool isDraft;

  /// Note libre (déclencheur, symptôme, aura, contexte).
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CrisisEvent(
      {required this.id,
      required this.startedAt,
      this.endedAt,
      this.severity,
      required this.isDraft,
      this.note,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || severity != null) {
      map['severity'] = Variable<int>(severity);
    }
    map['is_draft'] = Variable<bool>(isDraft);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CrisisEventsCompanion toCompanion(bool nullToAbsent) {
    return CrisisEventsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      severity: severity == null && nullToAbsent
          ? const Value.absent()
          : Value(severity),
      isDraft: Value(isDraft),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CrisisEvent.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CrisisEvent(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      severity: serializer.fromJson<int?>(json['severity']),
      isDraft: serializer.fromJson<bool>(json['isDraft']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'severity': serializer.toJson<int?>(severity),
      'isDraft': serializer.toJson<bool>(isDraft),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CrisisEvent copyWith(
          {int? id,
          DateTime? startedAt,
          Value<DateTime?> endedAt = const Value.absent(),
          Value<int?> severity = const Value.absent(),
          bool? isDraft,
          Value<String?> note = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      CrisisEvent(
        id: id ?? this.id,
        startedAt: startedAt ?? this.startedAt,
        endedAt: endedAt.present ? endedAt.value : this.endedAt,
        severity: severity.present ? severity.value : this.severity,
        isDraft: isDraft ?? this.isDraft,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CrisisEvent copyWithCompanion(CrisisEventsCompanion data) {
    return CrisisEvent(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      severity: data.severity.present ? data.severity.value : this.severity,
      isDraft: data.isDraft.present ? data.isDraft.value : this.isDraft,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CrisisEvent(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('severity: $severity, ')
          ..write('isDraft: $isDraft, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, startedAt, endedAt, severity, isDraft, note, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CrisisEvent &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.severity == this.severity &&
          other.isDraft == this.isDraft &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CrisisEventsCompanion extends UpdateCompanion<CrisisEvent> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int?> severity;
  final Value<bool> isDraft;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CrisisEventsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.severity = const Value.absent(),
    this.isDraft = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CrisisEventsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.severity = const Value.absent(),
    this.isDraft = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : startedAt = Value(startedAt);
  static Insertable<CrisisEvent> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? severity,
    Expression<bool>? isDraft,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (severity != null) 'severity': severity,
      if (isDraft != null) 'is_draft': isDraft,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CrisisEventsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? startedAt,
      Value<DateTime?>? endedAt,
      Value<int?>? severity,
      Value<bool>? isDraft,
      Value<String?>? note,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return CrisisEventsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      severity: severity ?? this.severity,
      isDraft: isDraft ?? this.isDraft,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    if (isDraft.present) {
      map['is_draft'] = Variable<bool>(isDraft.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CrisisEventsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('severity: $severity, ')
          ..write('isDraft: $isDraft, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CrisisMedicationsTable extends CrisisMedications
    with TableInfo<$CrisisMedicationsTable, CrisisMedication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CrisisMedicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _crisisEventIdMeta =
      const VerificationMeta('crisisEventId');
  @override
  late final GeneratedColumn<int> crisisEventId = GeneratedColumn<int>(
      'crisis_event_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES crisis_events (id) ON DELETE CASCADE'));
  static const VerificationMeta _medicationIdMeta =
      const VerificationMeta('medicationId');
  @override
  late final GeneratedColumn<int> medicationId = GeneratedColumn<int>(
      'medication_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES medications (id) ON DELETE CASCADE'));
  static const VerificationMeta _medicationLogIdMeta =
      const VerificationMeta('medicationLogId');
  @override
  late final GeneratedColumn<int> medicationLogId = GeneratedColumn<int>(
      'medication_log_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES medication_logs (id) ON DELETE CASCADE'));
  static const VerificationMeta _dosageTakenMeta =
      const VerificationMeta('dosageTaken');
  @override
  late final GeneratedColumn<double> dosageTaken = GeneratedColumn<double>(
      'dosage_taken', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _takenAtMeta =
      const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
      'taken_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, crisisEventId, medicationId, medicationLogId, dosageTaken, takenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'crisis_medications';
  @override
  VerificationContext validateIntegrity(Insertable<CrisisMedication> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('crisis_event_id')) {
      context.handle(
          _crisisEventIdMeta,
          crisisEventId.isAcceptableOrUnknown(
              data['crisis_event_id']!, _crisisEventIdMeta));
    } else if (isInserting) {
      context.missing(_crisisEventIdMeta);
    }
    if (data.containsKey('medication_id')) {
      context.handle(
          _medicationIdMeta,
          medicationId.isAcceptableOrUnknown(
              data['medication_id']!, _medicationIdMeta));
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('medication_log_id')) {
      context.handle(
          _medicationLogIdMeta,
          medicationLogId.isAcceptableOrUnknown(
              data['medication_log_id']!, _medicationLogIdMeta));
    }
    if (data.containsKey('dosage_taken')) {
      context.handle(
          _dosageTakenMeta,
          dosageTaken.isAcceptableOrUnknown(
              data['dosage_taken']!, _dosageTakenMeta));
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta,
          takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CrisisMedication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CrisisMedication(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      crisisEventId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}crisis_event_id'])!,
      medicationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}medication_id'])!,
      medicationLogId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}medication_log_id']),
      dosageTaken: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}dosage_taken'])!,
      takenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}taken_at'])!,
    );
  }

  @override
  $CrisisMedicationsTable createAlias(String alias) {
    return $CrisisMedicationsTable(attachedDatabase, alias);
  }
}

class CrisisMedication extends DataClass
    implements Insertable<CrisisMedication> {
  final int id;
  final int crisisEventId;
  final int medicationId;

  /// Référence vers l'entrée `MedicationLogs` créée atomiquement pour la
  /// décrémentation de stock (permet un Undo cohérent et sans fuite de stock).
  final int? medicationLogId;
  final double dosageTaken;
  final DateTime takenAt;
  const CrisisMedication(
      {required this.id,
      required this.crisisEventId,
      required this.medicationId,
      this.medicationLogId,
      required this.dosageTaken,
      required this.takenAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['crisis_event_id'] = Variable<int>(crisisEventId);
    map['medication_id'] = Variable<int>(medicationId);
    if (!nullToAbsent || medicationLogId != null) {
      map['medication_log_id'] = Variable<int>(medicationLogId);
    }
    map['dosage_taken'] = Variable<double>(dosageTaken);
    map['taken_at'] = Variable<DateTime>(takenAt);
    return map;
  }

  CrisisMedicationsCompanion toCompanion(bool nullToAbsent) {
    return CrisisMedicationsCompanion(
      id: Value(id),
      crisisEventId: Value(crisisEventId),
      medicationId: Value(medicationId),
      medicationLogId: medicationLogId == null && nullToAbsent
          ? const Value.absent()
          : Value(medicationLogId),
      dosageTaken: Value(dosageTaken),
      takenAt: Value(takenAt),
    );
  }

  factory CrisisMedication.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CrisisMedication(
      id: serializer.fromJson<int>(json['id']),
      crisisEventId: serializer.fromJson<int>(json['crisisEventId']),
      medicationId: serializer.fromJson<int>(json['medicationId']),
      medicationLogId: serializer.fromJson<int?>(json['medicationLogId']),
      dosageTaken: serializer.fromJson<double>(json['dosageTaken']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'crisisEventId': serializer.toJson<int>(crisisEventId),
      'medicationId': serializer.toJson<int>(medicationId),
      'medicationLogId': serializer.toJson<int?>(medicationLogId),
      'dosageTaken': serializer.toJson<double>(dosageTaken),
      'takenAt': serializer.toJson<DateTime>(takenAt),
    };
  }

  CrisisMedication copyWith(
          {int? id,
          int? crisisEventId,
          int? medicationId,
          Value<int?> medicationLogId = const Value.absent(),
          double? dosageTaken,
          DateTime? takenAt}) =>
      CrisisMedication(
        id: id ?? this.id,
        crisisEventId: crisisEventId ?? this.crisisEventId,
        medicationId: medicationId ?? this.medicationId,
        medicationLogId: medicationLogId.present
            ? medicationLogId.value
            : this.medicationLogId,
        dosageTaken: dosageTaken ?? this.dosageTaken,
        takenAt: takenAt ?? this.takenAt,
      );
  CrisisMedication copyWithCompanion(CrisisMedicationsCompanion data) {
    return CrisisMedication(
      id: data.id.present ? data.id.value : this.id,
      crisisEventId: data.crisisEventId.present
          ? data.crisisEventId.value
          : this.crisisEventId,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      medicationLogId: data.medicationLogId.present
          ? data.medicationLogId.value
          : this.medicationLogId,
      dosageTaken:
          data.dosageTaken.present ? data.dosageTaken.value : this.dosageTaken,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CrisisMedication(')
          ..write('id: $id, ')
          ..write('crisisEventId: $crisisEventId, ')
          ..write('medicationId: $medicationId, ')
          ..write('medicationLogId: $medicationLogId, ')
          ..write('dosageTaken: $dosageTaken, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, crisisEventId, medicationId, medicationLogId, dosageTaken, takenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CrisisMedication &&
          other.id == this.id &&
          other.crisisEventId == this.crisisEventId &&
          other.medicationId == this.medicationId &&
          other.medicationLogId == this.medicationLogId &&
          other.dosageTaken == this.dosageTaken &&
          other.takenAt == this.takenAt);
}

class CrisisMedicationsCompanion extends UpdateCompanion<CrisisMedication> {
  final Value<int> id;
  final Value<int> crisisEventId;
  final Value<int> medicationId;
  final Value<int?> medicationLogId;
  final Value<double> dosageTaken;
  final Value<DateTime> takenAt;
  const CrisisMedicationsCompanion({
    this.id = const Value.absent(),
    this.crisisEventId = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.medicationLogId = const Value.absent(),
    this.dosageTaken = const Value.absent(),
    this.takenAt = const Value.absent(),
  });
  CrisisMedicationsCompanion.insert({
    this.id = const Value.absent(),
    required int crisisEventId,
    required int medicationId,
    this.medicationLogId = const Value.absent(),
    this.dosageTaken = const Value.absent(),
    required DateTime takenAt,
  })  : crisisEventId = Value(crisisEventId),
        medicationId = Value(medicationId),
        takenAt = Value(takenAt);
  static Insertable<CrisisMedication> custom({
    Expression<int>? id,
    Expression<int>? crisisEventId,
    Expression<int>? medicationId,
    Expression<int>? medicationLogId,
    Expression<double>? dosageTaken,
    Expression<DateTime>? takenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (crisisEventId != null) 'crisis_event_id': crisisEventId,
      if (medicationId != null) 'medication_id': medicationId,
      if (medicationLogId != null) 'medication_log_id': medicationLogId,
      if (dosageTaken != null) 'dosage_taken': dosageTaken,
      if (takenAt != null) 'taken_at': takenAt,
    });
  }

  CrisisMedicationsCompanion copyWith(
      {Value<int>? id,
      Value<int>? crisisEventId,
      Value<int>? medicationId,
      Value<int?>? medicationLogId,
      Value<double>? dosageTaken,
      Value<DateTime>? takenAt}) {
    return CrisisMedicationsCompanion(
      id: id ?? this.id,
      crisisEventId: crisisEventId ?? this.crisisEventId,
      medicationId: medicationId ?? this.medicationId,
      medicationLogId: medicationLogId ?? this.medicationLogId,
      dosageTaken: dosageTaken ?? this.dosageTaken,
      takenAt: takenAt ?? this.takenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (crisisEventId.present) {
      map['crisis_event_id'] = Variable<int>(crisisEventId.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<int>(medicationId.value);
    }
    if (medicationLogId.present) {
      map['medication_log_id'] = Variable<int>(medicationLogId.value);
    }
    if (dosageTaken.present) {
      map['dosage_taken'] = Variable<double>(dosageTaken.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CrisisMedicationsCompanion(')
          ..write('id: $id, ')
          ..write('crisisEventId: $crisisEventId, ')
          ..write('medicationId: $medicationId, ')
          ..write('medicationLogId: $medicationLogId, ')
          ..write('dosageTaken: $dosageTaken, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $MedicationLogsTable medicationLogs = $MedicationLogsTable(this);
  late final $CrisisEventsTable crisisEvents = $CrisisEventsTable(this);
  late final $CrisisMedicationsTable crisisMedications =
      $CrisisMedicationsTable(this);
  late final Index idxMedicationsTypeActive = Index(
      'idx_medications_type_active',
      'CREATE INDEX idx_medications_type_active ON medications (type, is_active)');
  late final Index idxMedLogsMedTakenAt = Index('idx_med_logs_med_taken_at',
      'CREATE INDEX idx_med_logs_med_taken_at ON medication_logs (medication_id, taken_at)');
  late final Index idxMedLogsTakenAt = Index('idx_med_logs_taken_at',
      'CREATE INDEX idx_med_logs_taken_at ON medication_logs (taken_at)');
  late final Index idxCrisisEventsStartedAt = Index(
      'idx_crisis_events_started_at',
      'CREATE INDEX idx_crisis_events_started_at ON crisis_events (started_at)');
  late final Index idxCrisisMedsCrisisId = Index('idx_crisis_meds_crisis_id',
      'CREATE INDEX idx_crisis_meds_crisis_id ON crisis_medications (crisis_event_id)');
  late final Index idxCrisisMedsMedId = Index('idx_crisis_meds_med_id',
      'CREATE INDEX idx_crisis_meds_med_id ON crisis_medications (medication_id)');
  late final Index idxCrisisMedsLogId = Index('idx_crisis_meds_log_id',
      'CREATE INDEX idx_crisis_meds_log_id ON crisis_medications (medication_log_id)');
  late final MedicationsDao medicationsDao =
      MedicationsDao(this as AppDatabase);
  late final CrisisEventsDao crisisEventsDao =
      CrisisEventsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        medications,
        medicationLogs,
        crisisEvents,
        crisisMedications,
        idxMedicationsTypeActive,
        idxMedLogsMedTakenAt,
        idxMedLogsTakenAt,
        idxCrisisEventsStartedAt,
        idxCrisisMedsCrisisId,
        idxCrisisMedsMedId,
        idxCrisisMedsLogId
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('medications',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('medication_logs', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('crisis_events',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('crisis_medications', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('medications',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('crisis_medications', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('medication_logs',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('crisis_medications', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$MedicationsTableCreateCompanionBuilder = MedicationsCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String> dosageLabel,
  required MedicationType type,
  Value<double> defaultDose,
  Value<String> unitLabel,
  required double currentStock,
  Value<double?> initialBoxSize,
  Value<int> refillThreshold,
  Value<bool> lowStockAlertSent,
  Value<List<String>> reminderTimes,
  Value<bool> reminderEnabled,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$MedicationsTableUpdateCompanionBuilder = MedicationsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> dosageLabel,
  Value<MedicationType> type,
  Value<double> defaultDose,
  Value<String> unitLabel,
  Value<double> currentStock,
  Value<double?> initialBoxSize,
  Value<int> refillThreshold,
  Value<bool> lowStockAlertSent,
  Value<List<String>> reminderTimes,
  Value<bool> reminderEnabled,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$MedicationsTableReferences
    extends BaseReferences<_$AppDatabase, $MedicationsTable, Medication> {
  $$MedicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MedicationLogsTable, List<MedicationLog>>
      _medicationLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.medicationLogs,
              aliasName: 'medications__id__medication_logs__medication_id');

  $$MedicationLogsTableProcessedTableManager get medicationLogsRefs {
    final manager = $$MedicationLogsTableTableManager($_db, $_db.medicationLogs)
        .filter((f) => f.medicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicationLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CrisisMedicationsTable, List<CrisisMedication>>
      _crisisMedicationsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.crisisMedications,
              aliasName: 'medications__id__crisis_medications__medication_id');

  $$CrisisMedicationsTableProcessedTableManager get crisisMedicationsRefs {
    final manager = $$CrisisMedicationsTableTableManager(
            $_db, $_db.crisisMedications)
        .filter((f) => f.medicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_crisisMedicationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dosageLabel => $composableBuilder(
      column: $table.dosageLabel, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MedicationType, MedicationType, String>
      get type => $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get defaultDose => $composableBuilder(
      column: $table.defaultDose, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitLabel => $composableBuilder(
      column: $table.unitLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentStock => $composableBuilder(
      column: $table.currentStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get initialBoxSize => $composableBuilder(
      column: $table.initialBoxSize,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get refillThreshold => $composableBuilder(
      column: $table.refillThreshold,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get lowStockAlertSent => $composableBuilder(
      column: $table.lowStockAlertSent,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get reminderTimes => $composableBuilder(
          column: $table.reminderTimes,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> medicationLogsRefs(
      Expression<bool> Function($$MedicationLogsTableFilterComposer f) f) {
    final $$MedicationLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.medicationLogs,
        getReferencedColumn: (t) => t.medicationId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationLogsTableFilterComposer(
              $db: $db,
              $table: $db.medicationLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> crisisMedicationsRefs(
      Expression<bool> Function($$CrisisMedicationsTableFilterComposer f) f) {
    final $$CrisisMedicationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.crisisMedications,
        getReferencedColumn: (t) => t.medicationId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisMedicationsTableFilterComposer(
              $db: $db,
              $table: $db.crisisMedications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dosageLabel => $composableBuilder(
      column: $table.dosageLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultDose => $composableBuilder(
      column: $table.defaultDose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitLabel => $composableBuilder(
      column: $table.unitLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentStock => $composableBuilder(
      column: $table.currentStock,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get initialBoxSize => $composableBuilder(
      column: $table.initialBoxSize,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get refillThreshold => $composableBuilder(
      column: $table.refillThreshold,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get lowStockAlertSent => $composableBuilder(
      column: $table.lowStockAlertSent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTimes => $composableBuilder(
      column: $table.reminderTimes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dosageLabel => $composableBuilder(
      column: $table.dosageLabel, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MedicationType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get defaultDose => $composableBuilder(
      column: $table.defaultDose, builder: (column) => column);

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<double> get currentStock => $composableBuilder(
      column: $table.currentStock, builder: (column) => column);

  GeneratedColumn<double> get initialBoxSize => $composableBuilder(
      column: $table.initialBoxSize, builder: (column) => column);

  GeneratedColumn<int> get refillThreshold => $composableBuilder(
      column: $table.refillThreshold, builder: (column) => column);

  GeneratedColumn<bool> get lowStockAlertSent => $composableBuilder(
      column: $table.lowStockAlertSent, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get reminderTimes =>
      $composableBuilder(
          column: $table.reminderTimes, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> medicationLogsRefs<T extends Object>(
      Expression<T> Function($$MedicationLogsTableAnnotationComposer a) f) {
    final $$MedicationLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.medicationLogs,
        getReferencedColumn: (t) => t.medicationId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.medicationLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> crisisMedicationsRefs<T extends Object>(
      Expression<T> Function($$CrisisMedicationsTableAnnotationComposer a) f) {
    final $$CrisisMedicationsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.crisisMedications,
            getReferencedColumn: (t) => t.medicationId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CrisisMedicationsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.crisisMedications,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$MedicationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MedicationsTable,
    Medication,
    $$MedicationsTableFilterComposer,
    $$MedicationsTableOrderingComposer,
    $$MedicationsTableAnnotationComposer,
    $$MedicationsTableCreateCompanionBuilder,
    $$MedicationsTableUpdateCompanionBuilder,
    (Medication, $$MedicationsTableReferences),
    Medication,
    PrefetchHooks Function(
        {bool medicationLogsRefs, bool crisisMedicationsRefs})> {
  $$MedicationsTableTableManager(_$AppDatabase db, $MedicationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> dosageLabel = const Value.absent(),
            Value<MedicationType> type = const Value.absent(),
            Value<double> defaultDose = const Value.absent(),
            Value<String> unitLabel = const Value.absent(),
            Value<double> currentStock = const Value.absent(),
            Value<double?> initialBoxSize = const Value.absent(),
            Value<int> refillThreshold = const Value.absent(),
            Value<bool> lowStockAlertSent = const Value.absent(),
            Value<List<String>> reminderTimes = const Value.absent(),
            Value<bool> reminderEnabled = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MedicationsCompanion(
            id: id,
            name: name,
            dosageLabel: dosageLabel,
            type: type,
            defaultDose: defaultDose,
            unitLabel: unitLabel,
            currentStock: currentStock,
            initialBoxSize: initialBoxSize,
            refillThreshold: refillThreshold,
            lowStockAlertSent: lowStockAlertSent,
            reminderTimes: reminderTimes,
            reminderEnabled: reminderEnabled,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> dosageLabel = const Value.absent(),
            required MedicationType type,
            Value<double> defaultDose = const Value.absent(),
            Value<String> unitLabel = const Value.absent(),
            required double currentStock,
            Value<double?> initialBoxSize = const Value.absent(),
            Value<int> refillThreshold = const Value.absent(),
            Value<bool> lowStockAlertSent = const Value.absent(),
            Value<List<String>> reminderTimes = const Value.absent(),
            Value<bool> reminderEnabled = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MedicationsCompanion.insert(
            id: id,
            name: name,
            dosageLabel: dosageLabel,
            type: type,
            defaultDose: defaultDose,
            unitLabel: unitLabel,
            currentStock: currentStock,
            initialBoxSize: initialBoxSize,
            refillThreshold: refillThreshold,
            lowStockAlertSent: lowStockAlertSent,
            reminderTimes: reminderTimes,
            reminderEnabled: reminderEnabled,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MedicationsTable, Medication>(table),
                    $$MedicationsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {medicationLogsRefs = false, crisisMedicationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (medicationLogsRefs) db.medicationLogs,
                if (crisisMedicationsRefs) db.crisisMedications
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (medicationLogsRefs)
                    await $_getPrefetchedDataByColumns<
                            Medication,
                            $MedicationsTable,
                            MedicationLog,
                            $MedicationLogsTable>(
                        currentTable: table,
                        referencedTable: $$MedicationsTableReferences
                            ._medicationLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MedicationsTableReferences(db, table, p0)
                                .medicationLogsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'medication_id',
                        typedResults: items),
                  if (crisisMedicationsRefs)
                    await $_getPrefetchedDataByColumns<
                            Medication,
                            $MedicationsTable,
                            CrisisMedication,
                            $CrisisMedicationsTable>(
                        currentTable: table,
                        referencedTable: $$MedicationsTableReferences
                            ._crisisMedicationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MedicationsTableReferences(db, table, p0)
                                .crisisMedicationsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'medication_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MedicationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MedicationsTable,
    Medication,
    $$MedicationsTableFilterComposer,
    $$MedicationsTableOrderingComposer,
    $$MedicationsTableAnnotationComposer,
    $$MedicationsTableCreateCompanionBuilder,
    $$MedicationsTableUpdateCompanionBuilder,
    (Medication, $$MedicationsTableReferences),
    Medication,
    PrefetchHooks Function(
        {bool medicationLogsRefs, bool crisisMedicationsRefs})>;
typedef $$MedicationLogsTableCreateCompanionBuilder = MedicationLogsCompanion
    Function({
  Value<int> id,
  required int medicationId,
  required DateTime takenAt,
  Value<String?> scheduledSlot,
  Value<double> dosageTaken,
  Value<double> stockDeducted,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$MedicationLogsTableUpdateCompanionBuilder = MedicationLogsCompanion
    Function({
  Value<int> id,
  Value<int> medicationId,
  Value<DateTime> takenAt,
  Value<String?> scheduledSlot,
  Value<double> dosageTaken,
  Value<double> stockDeducted,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

final class $$MedicationLogsTableReferences
    extends BaseReferences<_$AppDatabase, $MedicationLogsTable, MedicationLog> {
  $$MedicationLogsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) =>
      db.medications
          .createAlias('medication_logs__medication_id__medications__id');

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<int>('medication_id')!;

    final manager = $$MedicationsTableTableManager($_db, $_db.medications)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CrisisMedicationsTable, List<CrisisMedication>>
      _crisisMedicationsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.crisisMedications,
              aliasName:
                  'medication_logs__id__crisis_medications__medication_log_id');

  $$CrisisMedicationsTableProcessedTableManager get crisisMedicationsRefs {
    final manager = $$CrisisMedicationsTableTableManager(
            $_db, $_db.crisisMedications)
        .filter(
            (f) => f.medicationLogId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_crisisMedicationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MedicationLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduledSlot => $composableBuilder(
      column: $table.scheduledSlot, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get stockDeducted => $composableBuilder(
      column: $table.stockDeducted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableFilterComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> crisisMedicationsRefs(
      Expression<bool> Function($$CrisisMedicationsTableFilterComposer f) f) {
    final $$CrisisMedicationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.crisisMedications,
        getReferencedColumn: (t) => t.medicationLogId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisMedicationsTableFilterComposer(
              $db: $db,
              $table: $db.crisisMedications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MedicationLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduledSlot => $composableBuilder(
      column: $table.scheduledSlot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get stockDeducted => $composableBuilder(
      column: $table.stockDeducted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableOrderingComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MedicationLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get scheduledSlot => $composableBuilder(
      column: $table.scheduledSlot, builder: (column) => column);

  GeneratedColumn<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => column);

  GeneratedColumn<double> get stockDeducted => $composableBuilder(
      column: $table.stockDeducted, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableAnnotationComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> crisisMedicationsRefs<T extends Object>(
      Expression<T> Function($$CrisisMedicationsTableAnnotationComposer a) f) {
    final $$CrisisMedicationsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.crisisMedications,
            getReferencedColumn: (t) => t.medicationLogId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CrisisMedicationsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.crisisMedications,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$MedicationLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MedicationLogsTable,
    MedicationLog,
    $$MedicationLogsTableFilterComposer,
    $$MedicationLogsTableOrderingComposer,
    $$MedicationLogsTableAnnotationComposer,
    $$MedicationLogsTableCreateCompanionBuilder,
    $$MedicationLogsTableUpdateCompanionBuilder,
    (MedicationLog, $$MedicationLogsTableReferences),
    MedicationLog,
    PrefetchHooks Function({bool medicationId, bool crisisMedicationsRefs})> {
  $$MedicationLogsTableTableManager(
      _$AppDatabase db, $MedicationLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> medicationId = const Value.absent(),
            Value<DateTime> takenAt = const Value.absent(),
            Value<String?> scheduledSlot = const Value.absent(),
            Value<double> dosageTaken = const Value.absent(),
            Value<double> stockDeducted = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              MedicationLogsCompanion(
            id: id,
            medicationId: medicationId,
            takenAt: takenAt,
            scheduledSlot: scheduledSlot,
            dosageTaken: dosageTaken,
            stockDeducted: stockDeducted,
            notes: notes,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int medicationId,
            required DateTime takenAt,
            Value<String?> scheduledSlot = const Value.absent(),
            Value<double> dosageTaken = const Value.absent(),
            Value<double> stockDeducted = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              MedicationLogsCompanion.insert(
            id: id,
            medicationId: medicationId,
            takenAt: takenAt,
            scheduledSlot: scheduledSlot,
            dosageTaken: dosageTaken,
            stockDeducted: stockDeducted,
            notes: notes,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MedicationLogsTable, MedicationLog>(table),
                    $$MedicationLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {medicationId = false, crisisMedicationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (crisisMedicationsRefs) db.crisisMedications
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (medicationId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.medicationId,
                    referencedTable:
                        $$MedicationLogsTableReferences._medicationIdTable(db),
                    referencedColumn: $$MedicationLogsTableReferences
                        ._medicationIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (crisisMedicationsRefs)
                    await $_getPrefetchedDataByColumns<
                            MedicationLog,
                            $MedicationLogsTable,
                            CrisisMedication,
                            $CrisisMedicationsTable>(
                        currentTable: table,
                        referencedTable: $$MedicationLogsTableReferences
                            ._crisisMedicationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MedicationLogsTableReferences(db, table, p0)
                                .crisisMedicationsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'medication_log_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MedicationLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MedicationLogsTable,
    MedicationLog,
    $$MedicationLogsTableFilterComposer,
    $$MedicationLogsTableOrderingComposer,
    $$MedicationLogsTableAnnotationComposer,
    $$MedicationLogsTableCreateCompanionBuilder,
    $$MedicationLogsTableUpdateCompanionBuilder,
    (MedicationLog, $$MedicationLogsTableReferences),
    MedicationLog,
    PrefetchHooks Function({bool medicationId, bool crisisMedicationsRefs})>;
typedef $$CrisisEventsTableCreateCompanionBuilder = CrisisEventsCompanion
    Function({
  Value<int> id,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  Value<int?> severity,
  Value<bool> isDraft,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$CrisisEventsTableUpdateCompanionBuilder = CrisisEventsCompanion
    Function({
  Value<int> id,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<int?> severity,
  Value<bool> isDraft,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$CrisisEventsTableReferences
    extends BaseReferences<_$AppDatabase, $CrisisEventsTable, CrisisEvent> {
  $$CrisisEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CrisisMedicationsTable, List<CrisisMedication>>
      _crisisMedicationsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.crisisMedications,
              aliasName:
                  'crisis_events__id__crisis_medications__crisis_event_id');

  $$CrisisMedicationsTableProcessedTableManager get crisisMedicationsRefs {
    final manager = $$CrisisMedicationsTableTableManager(
            $_db, $_db.crisisMedications)
        .filter((f) => f.crisisEventId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_crisisMedicationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CrisisEventsTableFilterComposer
    extends Composer<_$AppDatabase, $CrisisEventsTable> {
  $$CrisisEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDraft => $composableBuilder(
      column: $table.isDraft, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> crisisMedicationsRefs(
      Expression<bool> Function($$CrisisMedicationsTableFilterComposer f) f) {
    final $$CrisisMedicationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.crisisMedications,
        getReferencedColumn: (t) => t.crisisEventId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisMedicationsTableFilterComposer(
              $db: $db,
              $table: $db.crisisMedications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CrisisEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $CrisisEventsTable> {
  $$CrisisEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get severity => $composableBuilder(
      column: $table.severity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDraft => $composableBuilder(
      column: $table.isDraft, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CrisisEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CrisisEventsTable> {
  $$CrisisEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<bool> get isDraft =>
      $composableBuilder(column: $table.isDraft, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> crisisMedicationsRefs<T extends Object>(
      Expression<T> Function($$CrisisMedicationsTableAnnotationComposer a) f) {
    final $$CrisisMedicationsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.crisisMedications,
            getReferencedColumn: (t) => t.crisisEventId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CrisisMedicationsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.crisisMedications,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$CrisisEventsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CrisisEventsTable,
    CrisisEvent,
    $$CrisisEventsTableFilterComposer,
    $$CrisisEventsTableOrderingComposer,
    $$CrisisEventsTableAnnotationComposer,
    $$CrisisEventsTableCreateCompanionBuilder,
    $$CrisisEventsTableUpdateCompanionBuilder,
    (CrisisEvent, $$CrisisEventsTableReferences),
    CrisisEvent,
    PrefetchHooks Function({bool crisisMedicationsRefs})> {
  $$CrisisEventsTableTableManager(_$AppDatabase db, $CrisisEventsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CrisisEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CrisisEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CrisisEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> endedAt = const Value.absent(),
            Value<int?> severity = const Value.absent(),
            Value<bool> isDraft = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CrisisEventsCompanion(
            id: id,
            startedAt: startedAt,
            endedAt: endedAt,
            severity: severity,
            isDraft: isDraft,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime startedAt,
            Value<DateTime?> endedAt = const Value.absent(),
            Value<int?> severity = const Value.absent(),
            Value<bool> isDraft = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CrisisEventsCompanion.insert(
            id: id,
            startedAt: startedAt,
            endedAt: endedAt,
            severity: severity,
            isDraft: isDraft,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CrisisEventsTable, CrisisEvent>(table),
                    $$CrisisEventsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({crisisMedicationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (crisisMedicationsRefs) db.crisisMedications
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (crisisMedicationsRefs)
                    await $_getPrefetchedDataByColumns<
                            CrisisEvent,
                            $CrisisEventsTable,
                            CrisisMedication,
                            $CrisisMedicationsTable>(
                        currentTable: table,
                        referencedTable: $$CrisisEventsTableReferences
                            ._crisisMedicationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CrisisEventsTableReferences(db, table, p0)
                                .crisisMedicationsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'crisis_event_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CrisisEventsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CrisisEventsTable,
    CrisisEvent,
    $$CrisisEventsTableFilterComposer,
    $$CrisisEventsTableOrderingComposer,
    $$CrisisEventsTableAnnotationComposer,
    $$CrisisEventsTableCreateCompanionBuilder,
    $$CrisisEventsTableUpdateCompanionBuilder,
    (CrisisEvent, $$CrisisEventsTableReferences),
    CrisisEvent,
    PrefetchHooks Function({bool crisisMedicationsRefs})>;
typedef $$CrisisMedicationsTableCreateCompanionBuilder
    = CrisisMedicationsCompanion Function({
  Value<int> id,
  required int crisisEventId,
  required int medicationId,
  Value<int?> medicationLogId,
  Value<double> dosageTaken,
  required DateTime takenAt,
});
typedef $$CrisisMedicationsTableUpdateCompanionBuilder
    = CrisisMedicationsCompanion Function({
  Value<int> id,
  Value<int> crisisEventId,
  Value<int> medicationId,
  Value<int?> medicationLogId,
  Value<double> dosageTaken,
  Value<DateTime> takenAt,
});

final class $$CrisisMedicationsTableReferences extends BaseReferences<
    _$AppDatabase, $CrisisMedicationsTable, CrisisMedication> {
  $$CrisisMedicationsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CrisisEventsTable _crisisEventIdTable(_$AppDatabase db) => db
      .crisisEvents
      .createAlias('crisis_medications__crisis_event_id__crisis_events__id');

  $$CrisisEventsTableProcessedTableManager get crisisEventId {
    final $_column = $_itemColumn<int>('crisis_event_id')!;

    final manager = $$CrisisEventsTableTableManager($_db, $_db.crisisEvents)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_crisisEventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) =>
      db.medications
          .createAlias('crisis_medications__medication_id__medications__id');

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<int>('medication_id')!;

    final manager = $$MedicationsTableTableManager($_db, $_db.medications)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MedicationLogsTable _medicationLogIdTable(_$AppDatabase db) =>
      db.medicationLogs.createAlias(
          'crisis_medications__medication_log_id__medication_logs__id');

  $$MedicationLogsTableProcessedTableManager? get medicationLogId {
    final $_column = $_itemColumn<int>('medication_log_id');
    if ($_column == null) return null;
    final manager = $$MedicationLogsTableTableManager($_db, $_db.medicationLogs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CrisisMedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $CrisisMedicationsTable> {
  $$CrisisMedicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnFilters(column));

  $$CrisisEventsTableFilterComposer get crisisEventId {
    final $$CrisisEventsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.crisisEventId,
        referencedTable: $db.crisisEvents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisEventsTableFilterComposer(
              $db: $db,
              $table: $db.crisisEvents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableFilterComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationLogsTableFilterComposer get medicationLogId {
    final $$MedicationLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationLogId,
        referencedTable: $db.medicationLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationLogsTableFilterComposer(
              $db: $db,
              $table: $db.medicationLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CrisisMedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CrisisMedicationsTable> {
  $$CrisisMedicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnOrderings(column));

  $$CrisisEventsTableOrderingComposer get crisisEventId {
    final $$CrisisEventsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.crisisEventId,
        referencedTable: $db.crisisEvents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisEventsTableOrderingComposer(
              $db: $db,
              $table: $db.crisisEvents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableOrderingComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationLogsTableOrderingComposer get medicationLogId {
    final $$MedicationLogsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationLogId,
        referencedTable: $db.medicationLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationLogsTableOrderingComposer(
              $db: $db,
              $table: $db.medicationLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CrisisMedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CrisisMedicationsTable> {
  $$CrisisMedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get dosageTaken => $composableBuilder(
      column: $table.dosageTaken, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  $$CrisisEventsTableAnnotationComposer get crisisEventId {
    final $$CrisisEventsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.crisisEventId,
        referencedTable: $db.crisisEvents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CrisisEventsTableAnnotationComposer(
              $db: $db,
              $table: $db.crisisEvents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationId,
        referencedTable: $db.medications,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationsTableAnnotationComposer(
              $db: $db,
              $table: $db.medications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MedicationLogsTableAnnotationComposer get medicationLogId {
    final $$MedicationLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicationLogId,
        referencedTable: $db.medicationLogs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicationLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.medicationLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CrisisMedicationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CrisisMedicationsTable,
    CrisisMedication,
    $$CrisisMedicationsTableFilterComposer,
    $$CrisisMedicationsTableOrderingComposer,
    $$CrisisMedicationsTableAnnotationComposer,
    $$CrisisMedicationsTableCreateCompanionBuilder,
    $$CrisisMedicationsTableUpdateCompanionBuilder,
    (CrisisMedication, $$CrisisMedicationsTableReferences),
    CrisisMedication,
    PrefetchHooks Function(
        {bool crisisEventId, bool medicationId, bool medicationLogId})> {
  $$CrisisMedicationsTableTableManager(
      _$AppDatabase db, $CrisisMedicationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CrisisMedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CrisisMedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CrisisMedicationsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> crisisEventId = const Value.absent(),
            Value<int> medicationId = const Value.absent(),
            Value<int?> medicationLogId = const Value.absent(),
            Value<double> dosageTaken = const Value.absent(),
            Value<DateTime> takenAt = const Value.absent(),
          }) =>
              CrisisMedicationsCompanion(
            id: id,
            crisisEventId: crisisEventId,
            medicationId: medicationId,
            medicationLogId: medicationLogId,
            dosageTaken: dosageTaken,
            takenAt: takenAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int crisisEventId,
            required int medicationId,
            Value<int?> medicationLogId = const Value.absent(),
            Value<double> dosageTaken = const Value.absent(),
            required DateTime takenAt,
          }) =>
              CrisisMedicationsCompanion.insert(
            id: id,
            crisisEventId: crisisEventId,
            medicationId: medicationId,
            medicationLogId: medicationLogId,
            dosageTaken: dosageTaken,
            takenAt: takenAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CrisisMedicationsTable, CrisisMedication>(
                        table),
                    $$CrisisMedicationsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {crisisEventId = false,
              medicationId = false,
              medicationLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (crisisEventId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.crisisEventId,
                    referencedTable: $$CrisisMedicationsTableReferences
                        ._crisisEventIdTable(db),
                    referencedColumn: $$CrisisMedicationsTableReferences
                        ._crisisEventIdTable(db)
                        .id,
                  ) as T;
                }
                if (medicationId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.medicationId,
                    referencedTable: $$CrisisMedicationsTableReferences
                        ._medicationIdTable(db),
                    referencedColumn: $$CrisisMedicationsTableReferences
                        ._medicationIdTable(db)
                        .id,
                  ) as T;
                }
                if (medicationLogId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.medicationLogId,
                    referencedTable: $$CrisisMedicationsTableReferences
                        ._medicationLogIdTable(db),
                    referencedColumn: $$CrisisMedicationsTableReferences
                        ._medicationLogIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CrisisMedicationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CrisisMedicationsTable,
    CrisisMedication,
    $$CrisisMedicationsTableFilterComposer,
    $$CrisisMedicationsTableOrderingComposer,
    $$CrisisMedicationsTableAnnotationComposer,
    $$CrisisMedicationsTableCreateCompanionBuilder,
    $$CrisisMedicationsTableUpdateCompanionBuilder,
    (CrisisMedication, $$CrisisMedicationsTableReferences),
    CrisisMedication,
    PrefetchHooks Function(
        {bool crisisEventId, bool medicationId, bool medicationLogId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$MedicationLogsTableTableManager get medicationLogs =>
      $$MedicationLogsTableTableManager(_db, _db.medicationLogs);
  $$CrisisEventsTableTableManager get crisisEvents =>
      $$CrisisEventsTableTableManager(_db, _db.crisisEvents);
  $$CrisisMedicationsTableTableManager get crisisMedications =>
      $$CrisisMedicationsTableTableManager(_db, _db.crisisMedications);
}
