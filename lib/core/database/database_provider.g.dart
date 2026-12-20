// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Instance singleton de la base Drift locale (surcouchable dans les tests).

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Instance singleton de la base Drift locale (surcouchable dans les tests).

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Instance singleton de la base Drift locale (surcouchable dans les tests).
  AppDatabaseProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appDatabaseProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'8c7fb583737b35e44dd8ca0588453404ef77bcc3';

@ProviderFor(medicationsDao)
final medicationsDaoProvider = MedicationsDaoProvider._();

final class MedicationsDaoProvider
    extends $FunctionalProvider<MedicationsDao, MedicationsDao, MedicationsDao>
    with $Provider<MedicationsDao> {
  MedicationsDaoProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'medicationsDaoProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$medicationsDaoHash();

  @$internal
  @override
  $ProviderElement<MedicationsDao> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MedicationsDao create(Ref ref) {
    return medicationsDao(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MedicationsDao value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MedicationsDao>(value),
    );
  }
}

String _$medicationsDaoHash() => r'b489db3d67827ef22858c0172a711590822798a3';

@ProviderFor(crisisEventsDao)
final crisisEventsDaoProvider = CrisisEventsDaoProvider._();

final class CrisisEventsDaoProvider extends $FunctionalProvider<CrisisEventsDao,
    CrisisEventsDao, CrisisEventsDao> with $Provider<CrisisEventsDao> {
  CrisisEventsDaoProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'crisisEventsDaoProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$crisisEventsDaoHash();

  @$internal
  @override
  $ProviderElement<CrisisEventsDao> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CrisisEventsDao create(Ref ref) {
    return crisisEventsDao(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CrisisEventsDao value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CrisisEventsDao>(value),
    );
  }
}

String _$crisisEventsDaoHash() => r'dfa2f90332282338f4851fa8e61692dec5ebf4f2';
