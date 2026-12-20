import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service natif Android Storage Access Framework (SAF) pour sauvegarder et
/// restaurer de vrais fichiers `.json` sans permission de stockage ni plugin tiers.
class BackupFileService {
  BackupFileService({
    MethodChannel? channel,
    bool? isAndroidOverride,
  })  : _channel = channel ?? const MethodChannel(channelName),
        _isAndroidOverride = isAndroidOverride;

  static const String channelName = 'app.dusk/backup_files';

  final MethodChannel _channel;
  final bool? _isAndroidOverride;

  bool get isSupported =>
      _isAndroidOverride ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Ouvre le sélecteur natif Android pour enregistrer le fichier `.json`.
  /// Retourne `true` si sauvegardé, `false` si annulé ou non supporté.
  Future<bool> saveJsonFile({
    required String filename,
    required String content,
  }) async {
    if (!isSupported) {
      return false;
    }
    try {
      final bool? saved = await _channel.invokeMethod<bool>(
        'saveJsonFile',
        <String, Object>{
          'filename': filename,
          'content': content,
        },
      );
      return saved ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Ouvre le sélecteur natif Android pour choisir un fichier `.json` existant.
  /// Retourne le contenu UTF-8 ou `null` si annulé / non supporté.
  Future<String?> pickJsonFile() async {
    if (!isSupported) {
      return null;
    }
    try {
      return await _channel.invokeMethod<String>('pickJsonFile');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

final Provider<BackupFileService> backupFileServiceProvider =
    Provider<BackupFileService>((Ref ref) => BackupFileService());
