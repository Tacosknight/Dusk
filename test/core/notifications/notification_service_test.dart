import 'package:dusk/core/database/database.dart';
import 'package:dusk/core/notifications/battery_optimization_service.dart';
import 'package:dusk/core/notifications/notification_channels.dart';
import 'package:dusk/core/notifications/notification_diagnostic_state.dart';
import 'package:dusk/core/notifications/notification_platform_adapter.dart';
import 'package:dusk/core/notifications/notification_providers.dart';
import 'package:dusk/core/notifications/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _ScheduledCall {
  const _ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledDate,
    required this.mode,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final tz.TZDateTime scheduledDate;
  final AndroidScheduleMode mode;
  final String? payload;
}

class _ShownLowStockCall {
  const _ShownLowStockCall({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final String? payload;
}

class _FakeNotificationAdapter implements NotificationPlatformAdapter {
  bool notificationsEnabled = true;
  bool exactAlarmsGranted = true;
  bool initialized = false;
  int cancelAllPendingCount = 0;
  final List<int> cancelledIds = <int>[];
  final List<_ScheduledCall> scheduledCalls = <_ScheduledCall>[];
  final List<_ShownLowStockCall> lowStockCalls = <_ShownLowStockCall>[];

  int quickCrisisShownCount = 0;
  final List<({String title, String body})> crisisConfirmations =
      <({String title, String body})>[];

  @override
  Future<void> initialize({
    void Function(NotificationResponse response)? onNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onBackgroundNotificationResponse,
  }) async {
    initialized = true;
  }

  @override
  Future<bool> areNotificationsEnabled() async => notificationsEnabled;

  @override
  Future<bool> requestNotificationsPermission() async => notificationsEnabled;

  @override
  Future<bool> canScheduleExactNotifications() async => exactAlarmsGranted;

  @override
  Future<bool> requestExactAlarmsPermission() async => exactAlarmsGranted;

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
  }) async {
    scheduledCalls.add(
      _ScheduledCall(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        mode: androidScheduleMode,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> showLowStock({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    lowStockCalls.add(
      _ShownLowStockCall(
        id: id,
        title: title,
        body: body,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> showQuickCrisisNotification() async {
    quickCrisisShownCount++;
  }

  @override
  Future<void> showCrisisConfirmation({
    required String title,
    required String body,
  }) async {
    crisisConfirmations.add((title: title, body: body));
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAllPending() async {
    cancelAllPendingCount++;
    scheduledCalls.clear();
  }
}

class _FakeBatteryService extends BatteryOptimizationService {
  _FakeBatteryService(this.status);

  BatteryOptimizationStatus status;
  bool openedSettings = false;

  @override
  Future<BatteryOptimizationStatus> checkStatus() async => status;

  @override
  Future<bool> openBatteryOptimizationSettings() async {
    openedSettings = true;
    return true;
  }
}

Medication _buildMedication({
  required int id,
  required String name,
  required MedicationType type,
  String dosageLabel = '40 mg',
  double currentStock = 20.0,
  List<String> reminderTimes = const <String>['08:00'],
  bool reminderEnabled = true,
  bool isActive = true,
}) {
  final DateTime now = DateTime(2026, 12, 20, 8, 0);
  return Medication(
    id: id,
    name: name,
    dosageLabel: dosageLabel,
    type: type,
    defaultDose: 1.0,
    unitLabel: 'comprimé',
    currentStock: currentStock,
    initialBoxSize: 30.0,
    refillThreshold: 5,
    lowStockAlertSent: false,
    reminderTimes: reminderTimes,
    reminderEnabled: reminderEnabled,
    isActive: isActive,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Paris'));
  });

  group('NotificationChannels & nextDailyOccurrence', () {
    test('génère des IDs déterministes et disjoints entre rappels et stock', () {
      final int slot0 = NotificationChannels.preventiveReminderId(1, 0);
      final int slot1 = NotificationChannels.preventiveReminderId(1, 1);
      final int stock1 = NotificationChannels.lowStockAlertId(1);

      expect(slot0, isNot(slot1));
      expect(stock1, isNot(slot0));
      expect(stock1, isNot(slot1));
    });

    test('parseSlotTime valide HH:mm et rejette les valeurs invalides', () {
      expect(NotificationChannels.parseSlotTime('08:00'), (hour: 8, minute: 0));
      expect(NotificationChannels.parseSlotTime('23:59'), (hour: 23, minute: 59));
      expect(NotificationChannels.parseSlotTime('24:00'), isNull);
      expect(NotificationChannels.parseSlotTime('12:60'), isNull);
      expect(NotificationChannels.parseSlotTime('invalid'), isNull);
    });

    test('nextDailyOccurrence planifie aujourd\'hui si futur, demain sinon', () {
      final tz.Location paris = tz.getLocation('Europe/Paris');
      final tz.TZDateTime now = tz.TZDateTime(paris, 2026, 12, 20, 10, 0);

      final tz.TZDateTime evening = NotificationService.nextDailyOccurrence(
        hour: 20,
        minute: 0,
        now: now,
        location: paris,
      );
      expect(evening, tz.TZDateTime(paris, 2026, 12, 20, 20, 0));

      final tz.TZDateTime morning = NotificationService.nextDailyOccurrence(
        hour: 8,
        minute: 0,
        now: now,
        location: paris,
      );
      expect(morning, tz.TZDateTime(paris, 2026, 12, 21, 8, 0));
    });
  });

  group('NotificationService — Exact Alarms, fallback Android 14+ & stock', () {
    late _FakeNotificationAdapter adapter;
    late _FakeBatteryService battery;
    late NotificationService service;

    setUp(() {
      adapter = _FakeNotificationAdapter();
      battery = _FakeBatteryService(BatteryOptimizationStatus.ignored);
      service = NotificationService(
        adapter: adapter,
        batteryOptimizationService: battery,
        localTimezoneResolver: () async => 'Europe/Paris',
      );
    });

    test('utilise exactAllowWhileIdle quand SCHEDULE_EXACT_ALARM est accordé',
        () async {
      await service.initialize();
      expect(adapter.initialized, isTrue);

      final Medication med = _buildMedication(
        id: 7,
        name: 'Propranolol',
        type: MedicationType.preventive,
        reminderTimes: const <String>['08:00', '20:00'],
      );

      final tz.Location paris = tz.getLocation('Europe/Paris');
      final ScheduleMedicationResult result =
          await service.schedulePreventiveMedication(
        med,
        now: tz.TZDateTime(paris, 2026, 12, 20, 9, 0),
      );

      expect(result.scheduledCount, 2);
      expect(result.usedMode, AndroidScheduleMode.exactAllowWhileIdle);
      expect(result.fallbackToInexact, isFalse);
      expect(adapter.scheduledCalls, hasLength(2));
      expect(
        adapter.scheduledCalls[0].scheduledDate,
        tz.TZDateTime(paris, 2026, 12, 21, 8, 0),
      );
      expect(
        adapter.scheduledCalls[1].scheduledDate,
        tz.TZDateTime(paris, 2026, 12, 20, 20, 0),
      );
    });

    test('bascule automatiquement en inexactAllowWhileIdle si refusé', () async {
      adapter.exactAlarmsGranted = false;
      final Medication med = _buildMedication(
        id: 2,
        name: 'Magnésium',
        dosageLabel: '',
        type: MedicationType.preventive,
        reminderTimes: const <String>['20:00'],
      );

      final ScheduleMedicationResult result =
          await service.schedulePreventiveMedication(med);

      expect(result.scheduledCount, 1);
      expect(result.usedMode, AndroidScheduleMode.inexactAllowWhileIdle);
      expect(result.fallbackToInexact, isTrue);
      expect(
        adapter.scheduledCalls.single.mode,
        AndroidScheduleMode.inexactAllowWhileIdle,
      );
    });

    test('ignore les traitements acute, archivés ou sans rappel actif', () async {
      final Medication acute = _buildMedication(
        id: 3,
        name: 'Sumatriptan',
        type: MedicationType.acute,
        reminderTimes: const <String>['08:00'],
      );
      final Medication archived = _buildMedication(
        id: 4,
        name: 'Topiramate',
        type: MedicationType.preventive,
        isActive: false,
      );
      final Medication disabled = _buildMedication(
        id: 5,
        name: 'Amitriptyline',
        type: MedicationType.preventive,
        reminderEnabled: false,
      );

      final int total = await service.rescheduleAllPreventiveReminders(
        <Medication>[acute, archived, disabled],
      );
      expect(total, 0);
      expect(adapter.cancelAllPendingCount, 1);
      expect(adapter.scheduledCalls, isEmpty);
    });

    test('showLowStockAlert formate correctement les demi-comprimés', () async {
      final Medication med = _buildMedication(
        id: 9,
        name: 'Sumatriptan',
        dosageLabel: '50 mg',
        type: MedicationType.acute,
        currentStock: 2.5,
      );

      await service.showLowStockAlert(med);
      expect(adapter.lowStockCalls, hasLength(1));
      expect(adapter.lowStockCalls.single.id, NotificationChannels.lowStockAlertId(9));
      expect(adapter.lowStockCalls.single.body, contains('2.5'));
    });

    test('affiche la notification permanente et la confirmation 1-Tap', () async {
      await service.showQuickCrisisNotification();
      expect(adapter.quickCrisisShownCount, 1);

      await service.showCrisisLoggedConfirmation(DateTime(2026, 12, 20, 23, 5));
      expect(adapter.crisisConfirmations, hasLength(1));
      expect(adapter.crisisConfirmations.single.title, 'Crise horodatée à 23:05');

      await service.cancelQuickCrisisNotification();
      expect(
        adapter.cancelledIds,
        contains(NotificationChannels.quickCrisisNotificationId),
      );
    });

    test('NotificationDiagnostic expose BatteryOptimizationStatus pour la bannière',
        () async {
      adapter.exactAlarmsGranted = false;
      battery.status = BatteryOptimizationStatus.optimized;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);

      final NotificationDiagnosticState diagnostic =
          await container.read(notificationDiagnosticProvider.future);
      expect(diagnostic.batteryOptimizationStatus, BatteryOptimizationStatus.optimized);
      expect(diagnostic.needsBatteryBanner, isTrue);
      expect(diagnostic.needsExactAlarmBanner, isTrue);
      expect(diagnostic.needsAttention, isTrue);
      expect(
        diagnostic.effectiveScheduleMode,
        AndroidScheduleMode.inexactAllowWhileIdle,
      );
    });
  });

  group('BatteryOptimizationService — MethodChannel', () {
    const MethodChannel channel =
        MethodChannel(BatteryOptimizationService.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('mappe true -> ignored, false -> optimized et non-Android -> unsupported',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'isIgnoringBatteryOptimizations') {
          return false;
        }
        if (call.method == 'openBatteryOptimizationSettings') {
          return true;
        }
        return null;
      });

      final BatteryOptimizationService androidService =
          BatteryOptimizationService(isAndroidOverride: true);
      expect(
        await androidService.checkStatus(),
        BatteryOptimizationStatus.optimized,
      );
      expect(await androidService.openBatteryOptimizationSettings(), isTrue);

      final BatteryOptimizationService iosService =
          BatteryOptimizationService(isAndroidOverride: false);
      expect(
        await iosService.checkStatus(),
        BatteryOptimizationStatus.unsupported,
      );
    });
  });
}
