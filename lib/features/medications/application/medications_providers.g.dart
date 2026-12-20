// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medications_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(activeMedications)
final activeMedicationsProvider = ActiveMedicationsFamily._();

final class ActiveMedicationsProvider extends $FunctionalProvider<
        AsyncValue<List<Medication>>,
        List<Medication>,
        Stream<List<Medication>>>
    with $FutureModifier<List<Medication>>, $StreamProvider<List<Medication>> {
  ActiveMedicationsProvider._(
      {required ActiveMedicationsFamily super.from,
      required MedicationType? super.argument})
      : super(
          retry: null,
          name: r'activeMedicationsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeMedicationsHash();

  @override
  String toString() {
    return r'activeMedicationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Medication>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Medication>> create(Ref ref) {
    final argument = this.argument as MedicationType?;
    return activeMedications(
      ref,
      type: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveMedicationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activeMedicationsHash() => r'5489ddd39fb3ff0c0641c83ff1efdcf9fc2b4d23';

final class ActiveMedicationsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Medication>>, MedicationType?> {
  ActiveMedicationsFamily._()
      : super(
          retry: null,
          name: r'activeMedicationsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  ActiveMedicationsProvider call({
    MedicationType? type,
  }) =>
      ActiveMedicationsProvider._(argument: type, from: this);

  @override
  String toString() => r'activeMedicationsProvider';
}

@ProviderFor(preventiveMedications)
final preventiveMedicationsProvider = PreventiveMedicationsProvider._();

final class PreventiveMedicationsProvider extends $FunctionalProvider<
        AsyncValue<List<Medication>>,
        List<Medication>,
        Stream<List<Medication>>>
    with $FutureModifier<List<Medication>>, $StreamProvider<List<Medication>> {
  PreventiveMedicationsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'preventiveMedicationsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$preventiveMedicationsHash();

  @$internal
  @override
  $StreamProviderElement<List<Medication>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Medication>> create(Ref ref) {
    return preventiveMedications(ref);
  }
}

String _$preventiveMedicationsHash() =>
    r'bd326c6400df48450f01008db33bb0954d531c3e';

@ProviderFor(acuteMedications)
final acuteMedicationsProvider = AcuteMedicationsProvider._();

final class AcuteMedicationsProvider extends $FunctionalProvider<
        AsyncValue<List<Medication>>,
        List<Medication>,
        Stream<List<Medication>>>
    with $FutureModifier<List<Medication>>, $StreamProvider<List<Medication>> {
  AcuteMedicationsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'acuteMedicationsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$acuteMedicationsHash();

  @$internal
  @override
  $StreamProviderElement<List<Medication>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Medication>> create(Ref ref) {
    return acuteMedications(ref);
  }
}

String _$acuteMedicationsHash() => r'f0a54a78621c02b3d0a5a599ca65884cbda66e33';

/// Flux réactif des médicaments actifs dont `currentStock <= refillThreshold`.

@ProviderFor(lowStockMedications)
final lowStockMedicationsProvider = LowStockMedicationsProvider._();

/// Flux réactif des médicaments actifs dont `currentStock <= refillThreshold`.

final class LowStockMedicationsProvider extends $FunctionalProvider<
        AsyncValue<List<Medication>>,
        List<Medication>,
        Stream<List<Medication>>>
    with $FutureModifier<List<Medication>>, $StreamProvider<List<Medication>> {
  /// Flux réactif des médicaments actifs dont `currentStock <= refillThreshold`.
  LowStockMedicationsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'lowStockMedicationsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lowStockMedicationsHash();

  @$internal
  @override
  $StreamProviderElement<List<Medication>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Medication>> create(Ref ref) {
    return lowStockMedications(ref);
  }
}

String _$lowStockMedicationsHash() =>
    r'787eaceb88fc312b25a9bb84ded0fcbd92201047';

@ProviderFor(logsForDay)
final logsForDayProvider = LogsForDayFamily._();

final class LogsForDayProvider extends $FunctionalProvider<
        AsyncValue<List<MedicationLogWithMedication>>,
        List<MedicationLogWithMedication>,
        Stream<List<MedicationLogWithMedication>>>
    with
        $FutureModifier<List<MedicationLogWithMedication>>,
        $StreamProvider<List<MedicationLogWithMedication>> {
  LogsForDayProvider._(
      {required LogsForDayFamily super.from, required DateTime super.argument})
      : super(
          retry: null,
          name: r'logsForDayProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$logsForDayHash();

  @override
  String toString() {
    return r'logsForDayProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<MedicationLogWithMedication>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<MedicationLogWithMedication>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return logsForDay(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LogsForDayProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$logsForDayHash() => r'cd4f5c05f128af959b102d9ab785ecf112cbbfb7';

final class LogsForDayFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<List<MedicationLogWithMedication>>,
            DateTime> {
  LogsForDayFamily._()
      : super(
          retry: null,
          name: r'logsForDayProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  LogsForDayProvider call(
    DateTime day,
  ) =>
      LogsForDayProvider._(argument: day, from: this);

  @override
  String toString() => r'logsForDayProvider';
}

/// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).

@ProviderFor(dailyPreventiveChecklist)
final dailyPreventiveChecklistProvider = DailyPreventiveChecklistFamily._();

/// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).

final class DailyPreventiveChecklistProvider extends $FunctionalProvider<
        AsyncValue<List<DailyPreventiveItem>>,
        List<DailyPreventiveItem>,
        FutureOr<List<DailyPreventiveItem>>>
    with
        $FutureModifier<List<DailyPreventiveItem>>,
        $FutureProvider<List<DailyPreventiveItem>> {
  /// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).
  DailyPreventiveChecklistProvider._(
      {required DailyPreventiveChecklistFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'dailyPreventiveChecklistProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dailyPreventiveChecklistHash();

  @override
  String toString() {
    return r'dailyPreventiveChecklistProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<DailyPreventiveItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<DailyPreventiveItem>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return dailyPreventiveChecklist(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DailyPreventiveChecklistProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dailyPreventiveChecklistHash() =>
    r'3b5a7a51389dad6a0adb52eba46dceb3b1258b63';

/// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).

final class DailyPreventiveChecklistFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<DailyPreventiveItem>>,
            DateTime> {
  DailyPreventiveChecklistFamily._()
      : super(
          retry: null,
          name: r'dailyPreventiveChecklistProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Construit la checklist quotidienne des traitements de fond (1 entrée par créneau).

  DailyPreventiveChecklistProvider call(
    DateTime day,
  ) =>
      DailyPreventiveChecklistProvider._(argument: day, from: this);

  @override
  String toString() => r'dailyPreventiveChecklistProvider';
}

/// Contrôleur des cas d'usage Médicaments (CRUD, prise atomique, Undo, recharge).
///
/// `keepAlive: true` indispensable en Riverpod 3 pour éviter la destruction
/// du `Ref` pendant un `await` SQLite appelé via `ref.read(...)`.

@ProviderFor(MedicationsController)
final medicationsControllerProvider = MedicationsControllerProvider._();

/// Contrôleur des cas d'usage Médicaments (CRUD, prise atomique, Undo, recharge).
///
/// `keepAlive: true` indispensable en Riverpod 3 pour éviter la destruction
/// du `Ref` pendant un `await` SQLite appelé via `ref.read(...)`.
final class MedicationsControllerProvider
    extends $NotifierProvider<MedicationsController, void> {
  /// Contrôleur des cas d'usage Médicaments (CRUD, prise atomique, Undo, recharge).
  ///
  /// `keepAlive: true` indispensable en Riverpod 3 pour éviter la destruction
  /// du `Ref` pendant un `await` SQLite appelé via `ref.read(...)`.
  MedicationsControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'medicationsControllerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$medicationsControllerHash();

  @$internal
  @override
  MedicationsController create() => MedicationsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$medicationsControllerHash() =>
    r'a7a6d8337d24cbba2d74bd0f572b263dca81cca2';

/// Contrôleur des cas d'usage Médicaments (CRUD, prise atomique, Undo, recharge).
///
/// `keepAlive: true` indispensable en Riverpod 3 pour éviter la destruction
/// du `Ref` pendant un `await` SQLite appelé via `ref.read(...)`.

abstract class _$MedicationsController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
