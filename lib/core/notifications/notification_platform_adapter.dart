import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'notification_channels.dart';

/// Port testable abstrayant `FlutterLocalNotificationsPlugin`.
abstract interface class NotificationPlatformAdapter {
  Future<void> initialize({
    void Function(NotificationResponse response)? onNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onBackgroundNotificationResponse,
  });

  Future<bool> areNotificationsEnabled();

  Future<bool> requestNotificationsPermission();

  Future<bool> canScheduleExactNotifications();

  Future<bool> requestExactAlarmsPermission();

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
  });

  Future<void> showLowStock({
    required int id,
    required String title,
    required String body,
    String? payload,
  });

  Future<void> showQuickCrisisNotification();

  Future<void> showCrisisConfirmation({
    required String title,
    required String body,
  });

  Future<void> cancel(int id);

  Future<void> cancelAllPending();
}

/// Implémentation production s'appuyant sur `flutter_local_notifications`.
class FlutterLocalNotificationsAdapter implements NotificationPlatformAdapter {
  FlutterLocalNotificationsAdapter({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _iosPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize({
    void Function(NotificationResponse response)? onNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onBackgroundNotificationResponse,
  }) async {
    const InitializationSettings settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
    );

    final AndroidFlutterLocalNotificationsPlugin? android = _androidPlugin;
    if (android != null) {
      await android.createNotificationChannel(
        NotificationChannels.preventiveAndroidChannel,
      );
      await android.createNotificationChannel(
        NotificationChannels.stockAndroidChannel,
      );
      await android.createNotificationChannel(
        NotificationChannels.quickCrisisAndroidChannel,
      );
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _androidPlugin;
    if (android != null) {
      return (await android.areNotificationsEnabled()) ?? false;
    }
    return true;
  }

  @override
  Future<bool> requestNotificationsPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _androidPlugin;
    if (android != null) {
      return (await android.requestNotificationsPermission()) ?? false;
    }
    final IOSFlutterLocalNotificationsPlugin? ios = _iosPlugin;
    if (ios != null) {
      return (await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          )) ??
          false;
    }
    return true;
  }

  @override
  Future<bool> canScheduleExactNotifications() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _androidPlugin;
    if (android != null) {
      return (await android.canScheduleExactNotifications()) ?? false;
    }
    return true;
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _androidPlugin;
    if (android != null) {
      return (await android.requestExactAlarmsPermission()) ?? false;
    }
    return true;
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
  }) {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        NotificationChannels.preventiveChannelId,
        NotificationChannels.preventiveChannelName,
        channelDescription: NotificationChannels.preventiveChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: androidScheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  @override
  Future<void> showLowStock({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        NotificationChannels.stockChannelId,
        NotificationChannels.stockChannelName,
        channelDescription: NotificationChannels.stockChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        category: AndroidNotificationCategory.status,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      ),
    );

    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  @override
  Future<void> showQuickCrisisNotification() {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        NotificationChannels.quickCrisisChannelId,
        NotificationChannels.quickCrisisChannelName,
        channelDescription: NotificationChannels.quickCrisisChannelDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        silent: true,
        showWhen: false,
        visibility: NotificationVisibility.public,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            NotificationChannels.quickCrisisActionId,
            'Déclarer une crise',
            showsUserInterface: false,
            cancelNotification: false,
          ),
        ],
      ),
    );

    return _plugin.show(
      id: NotificationChannels.quickCrisisNotificationId,
      title: 'Dusk — Accès rapide',
      body: 'Appuyez sur le bouton pour horodater une crise.',
      notificationDetails: details,
      payload: 'quick_crisis_bar',
    );
  }

  @override
  Future<void> showCrisisConfirmation({
    required String title,
    required String body,
  }) {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        NotificationChannels.stockChannelId,
        NotificationChannels.stockChannelName,
        channelDescription: NotificationChannels.stockChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        autoCancel: true,
        enableVibration: true,
      ),
    );

    return _plugin.show(
      id: NotificationChannels.crisisConfirmationNotificationId,
      title: title,
      body: body,
      notificationDetails: details,
      payload: 'crisis_logged',
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAllPending() => _plugin.cancelAllPendingNotifications();
}
