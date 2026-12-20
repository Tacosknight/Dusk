// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(batteryOptimizationService)
final batteryOptimizationServiceProvider =
    BatteryOptimizationServiceProvider._();

final class BatteryOptimizationServiceProvider extends $FunctionalProvider<
    BatteryOptimizationService,
    BatteryOptimizationService,
    BatteryOptimizationService> with $Provider<BatteryOptimizationService> {
  BatteryOptimizationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'batteryOptimizationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$batteryOptimizationServiceHash();

  @$internal
  @override
  $ProviderElement<BatteryOptimizationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BatteryOptimizationService create(Ref ref) {
    return batteryOptimizationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BatteryOptimizationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BatteryOptimizationService>(value),
    );
  }
}

String _$batteryOptimizationServiceHash() =>
    r'eb3b39876d3d0a14c0a67aa8bcdbb736d3f9bdeb';

@ProviderFor(notificationService)
final notificationServiceProvider = NotificationServiceProvider._();

final class NotificationServiceProvider extends $FunctionalProvider<
    NotificationService,
    NotificationService,
    NotificationService> with $Provider<NotificationService> {
  NotificationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'notificationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationServiceHash();

  @$internal
  @override
  $ProviderElement<NotificationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotificationService create(Ref ref) {
    return notificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationService>(value),
    );
  }
}

String _$notificationServiceHash() =>
    r'e89dfaae599d3cd508fd21a5eb3818fafb0367ab';

/// Contrôleur réactif exposant `NotificationDiagnosticState` (dont
/// `BatteryOptimizationStatus`) pour la bannière d'aide discrète dans l'UI.

@ProviderFor(NotificationDiagnostic)
final notificationDiagnosticProvider = NotificationDiagnosticProvider._();

/// Contrôleur réactif exposant `NotificationDiagnosticState` (dont
/// `BatteryOptimizationStatus`) pour la bannière d'aide discrète dans l'UI.
final class NotificationDiagnosticProvider extends $AsyncNotifierProvider<
    NotificationDiagnostic, NotificationDiagnosticState> {
  /// Contrôleur réactif exposant `NotificationDiagnosticState` (dont
  /// `BatteryOptimizationStatus`) pour la bannière d'aide discrète dans l'UI.
  NotificationDiagnosticProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'notificationDiagnosticProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationDiagnosticHash();

  @$internal
  @override
  NotificationDiagnostic create() => NotificationDiagnostic();
}

String _$notificationDiagnosticHash() =>
    r'61aa6fef87f170a8922e4596d1e6c0f630451875';

/// Contrôleur réactif exposant `NotificationDiagnosticState` (dont
/// `BatteryOptimizationStatus`) pour la bannière d'aide discrète dans l'UI.

abstract class _$NotificationDiagnostic
    extends $AsyncNotifier<NotificationDiagnosticState> {
  FutureOr<NotificationDiagnosticState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NotificationDiagnosticState>,
        NotificationDiagnosticState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<NotificationDiagnosticState>,
            NotificationDiagnosticState>,
        AsyncValue<NotificationDiagnosticState>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
