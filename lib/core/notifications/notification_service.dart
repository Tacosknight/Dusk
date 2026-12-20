import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../database/database.dart';
import 'battery_optimization_service.dart';
import 'low_stock_notifier.dart';
import 'notification_channels.dart';
import 'notification_diagnostic_state.dart';
import 'notification_platform_adapter.dart';

/// Service local de rappels anti-Doze (Exact Alarms) et d'alertes stock bas.
class NotificationService implements LowStockNotifier {
  NotificationService({
    NotificationPlatformAdapter? adapter,
    BatteryOptimizationService? batteryOptimizationService,
    Future<String> Function()? localTimezoneResolver,
  })  : _adapter = adapter ?? FlutterLocalNotificationsAdapter(),
        _batteryService =
            batteryOptimizationService ?? BatteryOptimizationService(),
        _localTimezoneResolver = localTimezoneResolver ?? _defaultTimezone;

  final NotificationPlatformAdapter _adapter;
  final BatteryOptimizationService _batteryService;
  final Future<String> Function() _localTimezoneResolver;

  bool _initialized = false;

  static Future<String> _defaultTimezone() async {
    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    return info.identifier;
  }

  /// Initialise les fuseaux horaires et les canaux locaux Android/iOS.
  Future<void> initialize({
    void Function(NotificationResponse response)? onNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onBackgroundNotificationResponse,
  }) async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    try {
      final String tzName = await _localTimezoneResolver();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    await _adapter.initialize(
      onNotificationResponse: onNotificationResponse,
      onBackgroundNotificationResponse: onBackgroundNotificationResponse,
    );
    _initialized = true;
  }

  /// Diagnostique l'état actuel des permissions et de l'optimisation batterie.
  Future<NotificationDiagnosticState> diagnose() async {
    final bool notificationsGranted = await _adapter.areNotificationsEnabled();
    final bool exactAlarmsGranted =
        await _adapter.canScheduleExactNotifications();
    final BatteryOptimizationStatus batteryStatus =
        await _batteryService.checkStatus();

    return NotificationDiagnosticState(
      notificationsGranted: notificationsGranted,
      exactAlarmsGranted: exactAlarmsGranted,
      batteryOptimizationStatus: batteryStatus,
    );
  }

  /// Demande les permissions Android 13/14+ (`POST_NOTIFICATIONS` et
  /// `SCHEDULE_EXACT_ALARM`) puis retourne le diagnostic à jour.
  Future<NotificationDiagnosticState> requestPermissionsAndDiagnose() async {
    final bool notificationsGranted =
        await _adapter.requestNotificationsPermission();

    bool exactAlarmsGranted = await _adapter.canScheduleExactNotifications();
    if (!exactAlarmsGranted) {
      exactAlarmsGranted = await _adapter.requestExactAlarmsPermission();
    }

    final BatteryOptimizationStatus batteryStatus =
        await _batteryService.checkStatus();

    return NotificationDiagnosticState(
      notificationsGranted: notificationsGranted,
      exactAlarmsGranted: exactAlarmsGranted,
      batteryOptimizationStatus: batteryStatus,
    );
  }

  /// Ouvre les réglages Android d'exemption d'optimisation batterie.
  Future<bool> openBatteryOptimizationSettings() {
    return _batteryService.openBatteryOptimizationSettings();
  }

  /// Calcule la prochaine occurrence locale du créneau `hour:minute`.
  static tz.TZDateTime nextDailyOccurrence({
    required int hour,
    required int minute,
    tz.TZDateTime? now,
    tz.Location? location,
  }) {
    final tz.Location loc = location ?? tz.local;
    final tz.TZDateTime reference = now ?? tz.TZDateTime.now(loc);
    tz.TZDateTime candidate = tz.TZDateTime(
      loc,
      reference.year,
      reference.month,
      reference.day,
      hour,
      minute,
    );
    if (!candidate.isAfter(reference)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Planifie les rappels quotidiens d'un traitement de fond (`preventive`).
  ///
  /// Utilise `AndroidScheduleMode.exactAllowWhileIdle` si autorisé, sinon
  /// bascule automatiquement en `inexactAllowWhileIdle` pour ne jamais bloquer
  /// le suivi utilisateur sur Android 14+.
  Future<ScheduleMedicationResult> schedulePreventiveMedication(
    Medication medication, {
    tz.TZDateTime? now,
  }) async {
    await cancelMedicationReminders(medication.id);

    final bool exactGranted = await _adapter.canScheduleExactNotifications();
    final AndroidScheduleMode mode = exactGranted
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    if (medication.type != MedicationType.preventive ||
        !medication.isActive ||
        !medication.reminderEnabled ||
        medication.reminderTimes.isEmpty) {
      return ScheduleMedicationResult(
        scheduledCount: 0,
        usedMode: mode,
        fallbackToInexact: !exactGranted,
      );
    }

    final String medTitle = medication.dosageLabel.isEmpty
        ? medication.name
        : '${medication.name} ${medication.dosageLabel}';

    int scheduledCount = 0;
    final int limit = medication.reminderTimes.length >
            NotificationChannels.maxSlotsPerMedication
        ? NotificationChannels.maxSlotsPerMedication
        : medication.reminderTimes.length;

    for (int i = 0; i < limit; i++) {
      final String slot = medication.reminderTimes[i];
      final ({int hour, int minute})? parsed =
          NotificationChannels.parseSlotTime(slot);
      if (parsed == null) {
        continue;
      }

      final tz.TZDateTime nextDate = nextDailyOccurrence(
        hour: parsed.hour,
        minute: parsed.minute,
        now: now,
      );

      await _adapter.scheduleDaily(
        id: NotificationChannels.preventiveReminderId(medication.id, i),
        title: 'Traitement de fond · $slot',
        body: '$medTitle — À prendre',
        scheduledDate: nextDate,
        androidScheduleMode: mode,
        payload: 'preventive:${medication.id}:$slot',
      );
      scheduledCount++;
    }

    return ScheduleMedicationResult(
      scheduledCount: scheduledCount,
      usedMode: mode,
      fallbackToInexact: !exactGranted,
    );
  }

  /// Annule tous les créneaux planifiés pour un médicament donné.
  Future<void> cancelMedicationReminders(int medicationId) async {
    for (int i = 0; i < NotificationChannels.maxSlotsPerMedication; i++) {
      await _adapter.cancel(
        NotificationChannels.preventiveReminderId(medicationId, i),
      );
    }
  }

  /// Réconcilie l'ensemble des rappels planifiés avec l'état courant de Drift
  /// (à appeler au démarrage de l'application en complément du BootReceiver).
  Future<int> rescheduleAllPreventiveReminders(
    List<Medication> medications, {
    tz.TZDateTime? now,
  }) async {
    await _adapter.cancelAllPending();

    int totalScheduled = 0;
    for (final Medication med in medications) {
      if (med.type != MedicationType.preventive ||
          !med.isActive ||
          !med.reminderEnabled) {
        continue;
      }
      final ScheduleMedicationResult result =
          await schedulePreventiveMedication(med, now: now);
      totalScheduled += result.scheduledCount;
    }
    return totalScheduled;
  }

  /// Affiche la notification permanente discrète avec le bouton « Déclarer une crise ».
  Future<void> showQuickCrisisNotification() {
    return _adapter.showQuickCrisisNotification();
  }

  /// Masque la notification permanente d'accès rapide.
  Future<void> cancelQuickCrisisNotification() {
    return _adapter.cancel(NotificationChannels.quickCrisisNotificationId);
  }

  /// Envoie une brève confirmation avec vibration après un 1-Tap depuis la notif.
  Future<void> showCrisisLoggedConfirmation(DateTime timestamp) {
    final String hh = timestamp.hour.toString().padLeft(2, '0');
    final String mm = timestamp.minute.toString().padLeft(2, '0');
    return _adapter.showCrisisConfirmation(
      title: 'Crise horodatée à $hh:$mm',
      body: 'Brouillon enregistré dans Dusk. Complétez-le plus tard.',
    );
  }

  /// Déclenche la notification locale unique de renouvellement de stock.
  @override
  Future<void> showLowStockAlert(Medication medication) async {
    final String medTitle = medication.dosageLabel.isEmpty
        ? medication.name
        : '${medication.name} ${medication.dosageLabel}';
    final String stockDisplay =
        medication.currentStock == medication.currentStock.roundToDouble()
            ? medication.currentStock.toInt().toString()
            : medication.currentStock.toString();

    await _adapter.showLowStock(
      id: NotificationChannels.lowStockAlertId(medication.id),
      title: 'Stock bas · $medTitle',
      body: 'Plus que $stockDisplay ${medication.unitLabel}(s) — Pensez à renouveler.',
      payload: 'low_stock:${medication.id}',
    );
  }
}
