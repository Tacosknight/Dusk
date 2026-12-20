import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Ouvre un lien externe (ex. page GitHub) via Intent Android natif, avec repli
/// silencieux vers le presse-papiers hors Android.
class ExternalLinkService {
  const ExternalLinkService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'app.dusk/external_links';

  final MethodChannel _channel;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Retourne `true` si l'URL a été ouverte dans le navigateur système.
  Future<bool> openUrl(String url) async {
    if (_isAndroid) {
      try {
        final bool? opened = await _channel.invokeMethod<bool>(
          'openUrl',
          <String, Object?>{'url': url},
        );
        if (opened == true) {
          return true;
        }
      } on MissingPluginException {
        // Repli presse-papiers ci-dessous.
      } on PlatformException {
        // Repli presse-papiers ci-dessous.
      }
    }
    await Clipboard.setData(ClipboardData(text: url));
    return false;
  }
}
