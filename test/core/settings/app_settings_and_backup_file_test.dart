import 'dart:io';

import 'package:dusk/core/settings/app_settings_service.dart';
import 'package:dusk/features/reports/application/backup_file_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppSettingsService — préférence notification permanente', () {
    test('retourne true par défaut puis persiste false et true sur disque',
        () async {
      final Directory tempDir =
          await Directory.systemTemp.createTemp('dusk_settings_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final AppSettingsService service = AppSettingsService(
        directoryResolver: () async => tempDir,
      );

      expect(await service.isQuickCrisisNotificationEnabled(), isTrue);

      await service.setQuickCrisisNotificationEnabled(false);
      expect(await service.isQuickCrisisNotificationEnabled(), isFalse);

      // Nouvelle instance relisant le même dossier
      final AppSettingsService reloaded = AppSettingsService(
        directoryResolver: () async => tempDir,
      );
      expect(await reloaded.isQuickCrisisNotificationEnabled(), isFalse);

      await reloaded.setQuickCrisisNotificationEnabled(true);
      expect(await service.isQuickCrisisNotificationEnabled(), isTrue);
    });
  });

  group('BackupFileService — MethodChannel SAF natif Android', () {
    const MethodChannel channel = MethodChannel(BackupFileService.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('sauvegarde et lit un fichier JSON via SAF sur Android', () async {
      String? capturedFilename;
      String? capturedContent;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'saveJsonFile') {
          final Map<Object?, Object?> args =
              call.arguments as Map<Object?, Object?>;
          capturedFilename = args['filename'] as String?;
          capturedContent = args['content'] as String?;
          return true;
        }
        if (call.method == 'pickJsonFile') {
          return '{"schemaVersion":1}';
        }
        return null;
      });

      final BackupFileService androidService =
          BackupFileService(isAndroidOverride: true);
      expect(androidService.isSupported, isTrue);

      final bool saved = await androidService.saveJsonFile(
        filename: 'dusk_backup_2026-12-20.json',
        content: '{"schemaVersion":1}',
      );
      expect(saved, isTrue);
      expect(capturedFilename, 'dusk_backup_2026-12-20.json');
      expect(capturedContent, '{"schemaVersion":1}');

      final String? picked = await androidService.pickJsonFile();
      expect(picked, '{"schemaVersion":1}');

      final BackupFileService nonAndroid =
          BackupFileService(isAndroidOverride: false);
      expect(nonAndroid.isSupported, isFalse);
      expect(await nonAndroid.pickJsonFile(), isNull);
    });
  });
}
