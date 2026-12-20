// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(medicalPdfGenerator)
final medicalPdfGeneratorProvider = MedicalPdfGeneratorProvider._();

final class MedicalPdfGeneratorProvider extends $FunctionalProvider<
    MedicalPdfGenerator,
    MedicalPdfGenerator,
    MedicalPdfGenerator> with $Provider<MedicalPdfGenerator> {
  MedicalPdfGeneratorProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'medicalPdfGeneratorProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$medicalPdfGeneratorHash();

  @$internal
  @override
  $ProviderElement<MedicalPdfGenerator> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MedicalPdfGenerator create(Ref ref) {
    return medicalPdfGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MedicalPdfGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MedicalPdfGenerator>(value),
    );
  }
}

String _$medicalPdfGeneratorHash() =>
    r'b01a9f733a8fd357719c525d9a16f8e38a1fb367';

@ProviderFor(localBackupService)
final localBackupServiceProvider = LocalBackupServiceProvider._();

final class LocalBackupServiceProvider extends $FunctionalProvider<
    LocalBackupService,
    LocalBackupService,
    LocalBackupService> with $Provider<LocalBackupService> {
  LocalBackupServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'localBackupServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$localBackupServiceHash();

  @$internal
  @override
  $ProviderElement<LocalBackupService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalBackupService create(Ref ref) {
    return localBackupService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalBackupService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalBackupService>(value),
    );
  }
}

String _$localBackupServiceHash() =>
    r'd01427032ad8c7d95f2d4a4c2396d19283dfbe09';

/// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).

@ProviderFor(medicalReportData)
final medicalReportDataProvider = MedicalReportDataFamily._();

/// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).

final class MedicalReportDataProvider extends $FunctionalProvider<
        AsyncValue<MedicalReportData>,
        MedicalReportData,
        FutureOr<MedicalReportData>>
    with
        $FutureModifier<MedicalReportData>,
        $FutureProvider<MedicalReportData> {
  /// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).
  MedicalReportDataProvider._(
      {required MedicalReportDataFamily super.from,
      required ({
        ReportPeriod period,
        DateTime? referenceDate,
      })
          super.argument})
      : super(
          retry: null,
          name: r'medicalReportDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$medicalReportDataHash();

  @override
  String toString() {
    return r'medicalReportDataProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<MedicalReportData> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MedicalReportData> create(Ref ref) {
    final argument = this.argument as ({
      ReportPeriod period,
      DateTime? referenceDate,
    });
    return medicalReportData(
      ref,
      period: argument.period,
      referenceDate: argument.referenceDate,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MedicalReportDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$medicalReportDataHash() => r'81207f76d1acffbbe6d0787de2964253df2694a3';

/// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).

final class MedicalReportDataFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<MedicalReportData>,
            ({
              ReportPeriod period,
              DateTime? referenceDate,
            })> {
  MedicalReportDataFamily._()
      : super(
          retry: null,
          name: r'medicalReportDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Calcule les données complètes du rapport médical (30 ou 90 jours, gratuit).

  MedicalReportDataProvider call({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) =>
      MedicalReportDataProvider._(argument: (
        period: period,
        referenceDate: referenceDate,
      ), from: this);

  @override
  String toString() => r'medicalReportDataProvider';
}
