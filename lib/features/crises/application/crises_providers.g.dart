// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crises_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Flux chronologique de toutes les crises (`startedAt DESC, id DESC`).

@ProviderFor(allCrises)
final allCrisesProvider = AllCrisesProvider._();

/// Flux chronologique de toutes les crises (`startedAt DESC, id DESC`).

final class AllCrisesProvider extends $FunctionalProvider<
        AsyncValue<List<CrisisEvent>>,
        List<CrisisEvent>,
        Stream<List<CrisisEvent>>>
    with
        $FutureModifier<List<CrisisEvent>>,
        $StreamProvider<List<CrisisEvent>> {
  /// Flux chronologique de toutes les crises (`startedAt DESC, id DESC`).
  AllCrisesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'allCrisesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$allCrisesHash();

  @$internal
  @override
  $StreamProviderElement<List<CrisisEvent>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<CrisisEvent>> create(Ref ref) {
    return allCrises(ref);
  }
}

String _$allCrisesHash() => r'30128eb4e7df97eab0783a0851126deca2105288';

/// Flux de la crise ouverte la plus récente (`endedAt IS NULL`).

@ProviderFor(latestOpenCrisis)
final latestOpenCrisisProvider = LatestOpenCrisisProvider._();

/// Flux de la crise ouverte la plus récente (`endedAt IS NULL`).

final class LatestOpenCrisisProvider extends $FunctionalProvider<
        AsyncValue<CrisisEvent?>, CrisisEvent?, Stream<CrisisEvent?>>
    with $FutureModifier<CrisisEvent?>, $StreamProvider<CrisisEvent?> {
  /// Flux de la crise ouverte la plus récente (`endedAt IS NULL`).
  LatestOpenCrisisProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'latestOpenCrisisProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$latestOpenCrisisHash();

  @$internal
  @override
  $StreamProviderElement<CrisisEvent?> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<CrisisEvent?> create(Ref ref) {
    return latestOpenCrisis(ref);
  }
}

String _$latestOpenCrisisHash() => r'8faaf1e52589851b2f217571ad9c4584807a5c75';

/// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).

@ProviderFor(crisesForMonth)
final crisesForMonthProvider = CrisesForMonthFamily._();

/// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).

final class CrisesForMonthProvider extends $FunctionalProvider<
        AsyncValue<List<CrisisEvent>>,
        List<CrisisEvent>,
        Stream<List<CrisisEvent>>>
    with
        $FutureModifier<List<CrisisEvent>>,
        $StreamProvider<List<CrisisEvent>> {
  /// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).
  CrisesForMonthProvider._(
      {required CrisesForMonthFamily super.from,
      required ({
        int year,
        int month,
      })
          super.argument})
      : super(
          retry: null,
          name: r'crisesForMonthProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$crisesForMonthHash();

  @override
  String toString() {
    return r'crisesForMonthProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<CrisisEvent>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<CrisisEvent>> create(Ref ref) {
    final argument = this.argument as ({
      int year,
      int month,
    });
    return crisesForMonth(
      ref,
      year: argument.year,
      month: argument.month,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CrisesForMonthProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$crisesForMonthHash() => r'41d4bceaa3baba2d2e608cd2f13484827a5f15bc';

/// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).

final class CrisesForMonthFamily extends $Family
    with
        $FunctionalFamilyOverride<
            Stream<List<CrisisEvent>>,
            ({
              int year,
              int month,
            })> {
  CrisesForMonthFamily._()
      : super(
          retry: null,
          name: r'crisesForMonthProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Flux des crises d'un mois civil (`startedAt DESC, id DESC`).

  CrisesForMonthProvider call({
    required int year,
    required int month,
  }) =>
      CrisesForMonthProvider._(argument: (
        year: year,
        month: month,
      ), from: this);

  @override
  String toString() => r'crisesForMonthProvider';
}

/// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).

@ProviderFor(crisesWithMedicationsForPeriod)
final crisesWithMedicationsForPeriodProvider =
    CrisesWithMedicationsForPeriodFamily._();

/// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).

final class CrisesWithMedicationsForPeriodProvider extends $FunctionalProvider<
        AsyncValue<List<CrisisWithMedications>>,
        List<CrisisWithMedications>,
        FutureOr<List<CrisisWithMedications>>>
    with
        $FutureModifier<List<CrisisWithMedications>>,
        $FutureProvider<List<CrisisWithMedications>> {
  /// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).
  CrisesWithMedicationsForPeriodProvider._(
      {required CrisesWithMedicationsForPeriodFamily super.from,
      required ({
        DateTime start,
        DateTime end,
      })
          super.argument})
      : super(
          retry: null,
          name: r'crisesWithMedicationsForPeriodProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$crisesWithMedicationsForPeriodHash();

  @override
  String toString() {
    return r'crisesWithMedicationsForPeriodProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<CrisisWithMedications>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<CrisisWithMedications>> create(Ref ref) {
    final argument = this.argument as ({
      DateTime start,
      DateTime end,
    });
    return crisesWithMedicationsForPeriod(
      ref,
      start: argument.start,
      end: argument.end,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CrisesWithMedicationsForPeriodProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$crisesWithMedicationsForPeriodHash() =>
    r'c61f09a4d5eba11b8c52cfb131d455669e793ec3';

/// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).

final class CrisesWithMedicationsForPeriodFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<List<CrisisWithMedications>>,
            ({
              DateTime start,
              DateTime end,
            })> {
  CrisesWithMedicationsForPeriodFamily._()
      : super(
          retry: null,
          name: r'crisesWithMedicationsForPeriodProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Crises enrichies de leurs traitements PRN sur une période (`startedAt DESC`).

  CrisesWithMedicationsForPeriodProvider call({
    required DateTime start,
    required DateTime end,
  }) =>
      CrisesWithMedicationsForPeriodProvider._(argument: (
        start: start,
        end: end,
      ), from: this);

  @override
  String toString() => r'crisesWithMedicationsForPeriodProvider';
}

/// Détail complet d'une crise (avec ses traitements de crise associés).

@ProviderFor(crisisDetail)
final crisisDetailProvider = CrisisDetailFamily._();

/// Détail complet d'une crise (avec ses traitements de crise associés).

final class CrisisDetailProvider extends $FunctionalProvider<
        AsyncValue<CrisisWithMedications?>,
        CrisisWithMedications?,
        FutureOr<CrisisWithMedications?>>
    with
        $FutureModifier<CrisisWithMedications?>,
        $FutureProvider<CrisisWithMedications?> {
  /// Détail complet d'une crise (avec ses traitements de crise associés).
  CrisisDetailProvider._(
      {required CrisisDetailFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'crisisDetailProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$crisisDetailHash();

  @override
  String toString() {
    return r'crisisDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<CrisisWithMedications?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<CrisisWithMedications?> create(Ref ref) {
    final argument = this.argument as int;
    return crisisDetail(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CrisisDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$crisisDetailHash() => r'5084f04dff004a928e8488ac7197469ff41d68a1';

/// Détail complet d'une crise (avec ses traitements de crise associés).

final class CrisisDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CrisisWithMedications?>, int> {
  CrisisDetailFamily._()
      : super(
          retry: null,
          name: r'crisisDetailProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Détail complet d'une crise (avec ses traitements de crise associés).

  CrisisDetailProvider call(
    int crisisId,
  ) =>
      CrisisDetailProvider._(argument: crisisId, from: this);

  @override
  String toString() => r'crisisDetailProvider';
}

/// Agrégation par jour du mois pour le calendrier (crises + observance fond).

@ProviderFor(monthlyCalendarSummary)
final monthlyCalendarSummaryProvider = MonthlyCalendarSummaryFamily._();

/// Agrégation par jour du mois pour le calendrier (crises + observance fond).

final class MonthlyCalendarSummaryProvider extends $FunctionalProvider<
        AsyncValue<Map<int, CrisisCalendarDay>>,
        Map<int, CrisisCalendarDay>,
        FutureOr<Map<int, CrisisCalendarDay>>>
    with
        $FutureModifier<Map<int, CrisisCalendarDay>>,
        $FutureProvider<Map<int, CrisisCalendarDay>> {
  /// Agrégation par jour du mois pour le calendrier (crises + observance fond).
  MonthlyCalendarSummaryProvider._(
      {required MonthlyCalendarSummaryFamily super.from,
      required ({
        int year,
        int month,
      })
          super.argument})
      : super(
          retry: null,
          name: r'monthlyCalendarSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$monthlyCalendarSummaryHash();

  @override
  String toString() {
    return r'monthlyCalendarSummaryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Map<int, CrisisCalendarDay>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Map<int, CrisisCalendarDay>> create(Ref ref) {
    final argument = this.argument as ({
      int year,
      int month,
    });
    return monthlyCalendarSummary(
      ref,
      year: argument.year,
      month: argument.month,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyCalendarSummaryProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyCalendarSummaryHash() =>
    r'52637c4b7d7782ada1ab02ff799fa0bba7162914';

/// Agrégation par jour du mois pour le calendrier (crises + observance fond).

final class MonthlyCalendarSummaryFamily extends $Family
    with
        $FunctionalFamilyOverride<
            FutureOr<Map<int, CrisisCalendarDay>>,
            ({
              int year,
              int month,
            })> {
  MonthlyCalendarSummaryFamily._()
      : super(
          retry: null,
          name: r'monthlyCalendarSummaryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Agrégation par jour du mois pour le calendrier (crises + observance fond).

  MonthlyCalendarSummaryProvider call({
    required int year,
    required int month,
  }) =>
      MonthlyCalendarSummaryProvider._(argument: (
        year: year,
        month: month,
      ), from: this);

  @override
  String toString() => r'monthlyCalendarSummaryProvider';
}

/// Contrôleur des cas d'usage Crises (1-Tap, brouillon, backfill, PRN).
///
/// `keepAlive: true` indispensable en Riverpod 3 : sinon le contrôleur est
/// disposé pendant un `await` SQLite appelé via `ref.read(...)`, provoquant
/// une `UnmountedRefException` avant le retour UI (vibration / snackbar / pop).

@ProviderFor(CrisesController)
final crisesControllerProvider = CrisesControllerProvider._();

/// Contrôleur des cas d'usage Crises (1-Tap, brouillon, backfill, PRN).
///
/// `keepAlive: true` indispensable en Riverpod 3 : sinon le contrôleur est
/// disposé pendant un `await` SQLite appelé via `ref.read(...)`, provoquant
/// une `UnmountedRefException` avant le retour UI (vibration / snackbar / pop).
final class CrisesControllerProvider
    extends $NotifierProvider<CrisesController, void> {
  /// Contrôleur des cas d'usage Crises (1-Tap, brouillon, backfill, PRN).
  ///
  /// `keepAlive: true` indispensable en Riverpod 3 : sinon le contrôleur est
  /// disposé pendant un `await` SQLite appelé via `ref.read(...)`, provoquant
  /// une `UnmountedRefException` avant le retour UI (vibration / snackbar / pop).
  CrisesControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'crisesControllerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$crisesControllerHash();

  @$internal
  @override
  CrisesController create() => CrisesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$crisesControllerHash() => r'f732752385f4c435b37b79c93afc59347ec25aa4';

/// Contrôleur des cas d'usage Crises (1-Tap, brouillon, backfill, PRN).
///
/// `keepAlive: true` indispensable en Riverpod 3 : sinon le contrôleur est
/// disposé pendant un `await` SQLite appelé via `ref.read(...)`, provoquant
/// une `UnmountedRefException` avant le retour UI (vibration / snackbar / pop).

abstract class _$CrisesController extends $Notifier<void> {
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
