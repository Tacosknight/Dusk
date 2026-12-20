import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Pont léger vers le widget écran d'accueil Android et la tuile Quick Settings.
///
/// Sans effet sur les plateformes hors Android et en environnement de test.
class QuickCrisisLauncher {
  QuickCrisisLauncher({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'app.dusk/quick_crisis';

  final MethodChannel _channel;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Active l'écoute des déclenchements à chaud (`onNewIntent`) et retourne
  /// `true` si l'app a été lancée à froid depuis le widget ou la tuile.
  Future<bool> attachAndConsumePending({
    required Future<void> Function() onTrigger,
  }) async {
    if (!_isAndroid) {
      return false;
    }

    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onQuickCrisisTrigger') {
        await onTrigger();
      }
    });

    try {
      final bool? pending =
          await _channel.invokeMethod<bool>('consumePendingQuickCrisis');
      return pending ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Détache le handler lors de la destruction de l'interface racine.
  void detach() {
    if (!_isAndroid) {
      return;
    }
    _channel.setMethodCallHandler(null);
  }
}
