import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../notifications/notification_providers.dart';

/// Langue d'affichage de l'application (suit l'appareil par défaut).
enum AppLanguage {
  system,
  fr,
  en,
}

/// Persistance légère 100 % locale des préférences utilisateur (fichier JSON).
class AppSettingsService {
  AppSettingsService({
    Future<Directory> Function()? directoryResolver,
  }) : _directoryResolver =
            directoryResolver ?? getApplicationDocumentsDirectory;

  static const String _fileName = 'dusk_settings.json';
  static const String _quickCrisisKey = 'quickCrisisNotificationEnabled';
  static const String _languageKey = 'appLanguage';

  final Future<Directory> Function() _directoryResolver;

  Future<File?> _settingsFile() async {
    try {
      final Directory dir = await _directoryResolver();
      return File(p.join(dir.path, _fileName));
    } catch (_) {
      return null;
    }
  }

  Future<bool> isQuickCrisisNotificationEnabled() async {
    final File? file = await _settingsFile();
    if (file == null || !await file.exists()) {
      return true;
    }
    try {
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, Object?> &&
          decoded[_quickCrisisKey] is bool) {
        return decoded[_quickCrisisKey]! as bool;
      }
    } catch (_) {
      // Préférence corrompue : retour à la valeur par défaut.
    }
    return true;
  }

  Future<void> setQuickCrisisNotificationEnabled(bool enabled) async {
    final File? file = await _settingsFile();
    if (file == null) {
      return;
    }
    Map<String, Object?> data = <String, Object?>{};
    if (await file.exists()) {
      try {
        final Object? decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, Object?>) {
          data = Map<String, Object?>.from(decoded);
        }
      } catch (_) {
        data = <String, Object?>{};
      }
    }
    data[_quickCrisisKey] = enabled;
    await file.writeAsString(jsonEncode(data));
  }

  Future<AppLanguage> getAppLanguage() async {
    final File? file = await _settingsFile();
    if (file == null || !await file.exists()) {
      return AppLanguage.system;
    }
    try {
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, Object?> && decoded[_languageKey] is String) {
        final String raw = decoded[_languageKey]! as String;
        return AppLanguage.values.firstWhere(
          (AppLanguage v) => v.name == raw,
          orElse: () => AppLanguage.system,
        );
      }
    } catch (_) {
      // Préférence corrompue : retour à la langue système.
    }
    return AppLanguage.system;
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    final File? file = await _settingsFile();
    if (file == null) {
      return;
    }
    Map<String, Object?> data = <String, Object?>{};
    if (await file.exists()) {
      try {
        final Object? decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, Object?>) {
          data = Map<String, Object?>.from(decoded);
        }
      } catch (_) {
        data = <String, Object?>{};
      }
    }
    data[_languageKey] = language.name;
    await file.writeAsString(jsonEncode(data));
  }
}

final Provider<AppSettingsService> appSettingsServiceProvider =
    Provider<AppSettingsService>((Ref ref) => AppSettingsService());

class QuickCrisisNotificationSetting extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.watch(appSettingsServiceProvider).isQuickCrisisNotificationEnabled();
  }

  Future<void> setEnabled(bool enabled) async {
    await ref
        .read(appSettingsServiceProvider)
        .setQuickCrisisNotificationEnabled(enabled);
    state = AsyncValue<bool>.data(enabled);

    final notificationService = ref.read(notificationServiceProvider);
    if (enabled) {
      await notificationService.showQuickCrisisNotification();
    } else {
      await notificationService.cancelQuickCrisisNotification();
    }
  }
}

final AsyncNotifierProvider<QuickCrisisNotificationSetting, bool>
    quickCrisisNotificationSettingProvider =
    AsyncNotifierProvider<QuickCrisisNotificationSetting, bool>(
  QuickCrisisNotificationSetting.new,
);

class AppLanguageSetting extends AsyncNotifier<AppLanguage> {
  @override
  Future<AppLanguage> build() {
    return ref.watch(appSettingsServiceProvider).getAppLanguage();
  }

  Future<void> setLanguage(AppLanguage language) async {
    await ref.read(appSettingsServiceProvider).setAppLanguage(language);
    state = AsyncValue<AppLanguage>.data(language);
  }
}

final AsyncNotifierProvider<AppLanguageSetting, AppLanguage>
    appLanguageSettingProvider =
    AsyncNotifierProvider<AppLanguageSetting, AppLanguage>(
  AppLanguageSetting.new,
);
