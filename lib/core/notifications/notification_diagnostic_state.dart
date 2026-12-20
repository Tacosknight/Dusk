import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'battery_optimization_service.dart';

/// État agrégé des permissions et de la fiabilité anti-Doze sur l'appareil.
class NotificationDiagnosticState {
  const NotificationDiagnosticState({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
    required this.batteryOptimizationStatus,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;
  final BatteryOptimizationStatus batteryOptimizationStatus;

  /// Mode de planification Android effectif (fallback automatique si refusé).
  AndroidScheduleMode get effectiveScheduleMode => exactAlarmsGranted
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Vrai si une bannière discrète d'exemption batterie doit être proposée.
  bool get needsBatteryBanner =>
      batteryOptimizationStatus == BatteryOptimizationStatus.optimized;

  /// Vrai si les alarmes exactes Android 14+ ne sont pas autorisées.
  bool get needsExactAlarmBanner => !exactAlarmsGranted;

  /// Vrai si au moins un réglage système nuit à la fiabilité des rappels.
  bool get needsAttention =>
      !notificationsGranted || needsExactAlarmBanner || needsBatteryBanner;
}

/// Résultat de la planification des rappels d'un traitement de fond.
class ScheduleMedicationResult {
  const ScheduleMedicationResult({
    required this.scheduledCount,
    required this.usedMode,
    required this.fallbackToInexact,
  });

  final int scheduledCount;
  final AndroidScheduleMode usedMode;
  final bool fallbackToInexact;
}
