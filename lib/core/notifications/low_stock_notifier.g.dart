// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'low_stock_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Branché sur `NotificationService` en production, surcouchable en test.

@ProviderFor(lowStockNotifier)
final lowStockProvider = LowStockNotifierProvider._();

/// Branché sur `NotificationService` en production, surcouchable en test.

final class LowStockNotifierProvider extends $FunctionalProvider<
    LowStockNotifier,
    LowStockNotifier,
    LowStockNotifier> with $Provider<LowStockNotifier> {
  /// Branché sur `NotificationService` en production, surcouchable en test.
  LowStockNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'lowStockProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lowStockNotifierHash();

  @$internal
  @override
  $ProviderElement<LowStockNotifier> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LowStockNotifier create(Ref ref) {
    return lowStockNotifier(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LowStockNotifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LowStockNotifier>(value),
    );
  }
}

String _$lowStockNotifierHash() => r'6e656eca7bd27f2e48ef1dc33e338cef25592450';
