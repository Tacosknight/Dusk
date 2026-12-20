import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// État d'optimisation batterie Android pour la bannière d'aide discrète.
enum BatteryOptimizationStatus {
  /// L'application est exemptée de l'optimisation batterie (idéal anti-Doze).
  ignored,

  /// L'application est soumise à l'optimisation batterie Android (risque Doze).
  optimized,

  /// Plateforme non concernée (ex: iOS, Web, Desktop).
  unsupported,

  /// État indisponible (erreur canal natif ou version non détectée).
  unknown,
}

/// Service de diagnostic batterie Android via `MethodChannel` natif (0 dépendance).
class BatteryOptimizationService {
  BatteryOptimizationService({
    MethodChannel? channel,
    bool? isAndroidOverride,
  })  : _channel = channel ?? const MethodChannel(channelName),
        _isAndroidOverride = isAndroidOverride;

  static const String channelName = 'app.dusk/battery_optimization';

  final MethodChannel _channel;
  final bool? _isAndroidOverride;

  bool get _isAndroid =>
      _isAndroidOverride ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Vérifie si Dusk est soumise à l'optimisation batterie Android.
  Future<BatteryOptimizationStatus> checkStatus() async {
    if (!_isAndroid) {
      return BatteryOptimizationStatus.unsupported;
    }
    try {
      final bool? isIgnoring = await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
      if (isIgnoring == null) {
        return BatteryOptimizationStatus.unknown;
      }
      return isIgnoring
          ? BatteryOptimizationStatus.ignored
          : BatteryOptimizationStatus.optimized;
    } on PlatformException {
      return BatteryOptimizationStatus.unknown;
    } on MissingPluginException {
      return BatteryOptimizationStatus.unknown;
    }
  }

  /// Ouvre les réglages système Android d'optimisation batterie.
  Future<bool> openBatteryOptimizationSettings() async {
    if (!_isAndroid) {
      return false;
    }
    try {
      final bool? opened = await _channel.invokeMethod<bool>(
        'openBatteryOptimizationSettings',
      );
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
