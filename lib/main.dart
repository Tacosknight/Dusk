import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/database/database.dart';
import 'core/database/database_provider.dart';
import 'core/notifications/notification_channels.dart';
import 'core/notifications/notification_providers.dart';
import 'core/notifications/notification_service.dart';
import 'core/notifications/quick_crisis_handler.dart';
import 'core/settings/app_settings_service.dart';
import 'core/theme/dusk_theme.dart';
import 'features/crises/application/crises_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: DuskColors.background,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: DuskColors.surfaceContainer,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final ProviderContainer container = ProviderContainer();

  // Initialisation des notifications locales + raccourci permanent + Drift.
  final NotificationService notifications =
      container.read(notificationServiceProvider);
  await notifications.initialize(
    onBackgroundNotificationResponse: onBackgroundNotificationResponse,
    onNotificationResponse: (NotificationResponse response) async {
      if (response.actionId == NotificationChannels.quickCrisisActionId) {
        final CrisisEvent draft = await container
            .read(crisesControllerProvider.notifier)
            .declareOneTap();
        await notifications.showCrisisLoggedConfirmation(draft.startedAt);
        await notifications.showQuickCrisisNotification();
      }
    },
  );
  try {
    final bool quickEnabled = await container
        .read(appSettingsServiceProvider)
        .isQuickCrisisNotificationEnabled();
    if (quickEnabled) {
      await notifications.showQuickCrisisNotification();
    } else {
      await notifications.cancelQuickCrisisNotification();
    }
    final List<Medication> activeMeds =
        await container.read(medicationsDaoProvider).getActiveMedications();
    await notifications.rescheduleAllPreventiveReminders(activeMeds);
  } catch (_) {
    // Ne bloque jamais le démarrage hors-ligne en cas de plateforme desktop/test.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const DuskApp(),
    ),
  );
}
