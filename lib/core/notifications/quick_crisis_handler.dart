import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../database/database.dart';
import 'notification_channels.dart';
import 'notification_service.dart';

/// Handler exécuté en arrière-plan lorsque l'utilisateur appuie sur le bouton
/// « Déclarer une crise » dans la notification permanente Android.
///
/// Doit être une fonction top-level annotée `@pragma('vm:entry-point')`.
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  if (response.actionId != NotificationChannels.quickCrisisActionId) {
    return;
  }

  WidgetsFlutterBinding.ensureInitialized();

  final AppDatabase db = AppDatabase();
  try {
    final CrisisEvent draft = await db.crisisEventsDao.declareCrisisOneTap();
    final NotificationService notifications = NotificationService();
    await notifications.initialize();
    await notifications.showCrisisLoggedConfirmation(draft.startedAt);
    await notifications.showQuickCrisisNotification();
  } finally {
    await db.close();
  }
}
