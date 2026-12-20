import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'battery_optimization_service.dart';
import 'notification_diagnostic_state.dart';
import 'notification_service.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
BatteryOptimizationService batteryOptimizationService(Ref ref) {
  return BatteryOptimizationService();
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) {
  return NotificationService(
    batteryOptimizationService: ref.watch(batteryOptimizationServiceProvider),
  );
}

/// Contrôleur réactif exposant `NotificationDiagnosticState` (dont
/// `BatteryOptimizationStatus`) pour la bannière d'aide discrète dans l'UI.
@riverpod
class NotificationDiagnostic extends _$NotificationDiagnostic {
  @override
  Future<NotificationDiagnosticState> build() {
    return ref.watch(notificationServiceProvider).diagnose();
  }

  Future<NotificationDiagnosticState> refresh() async {
    final NotificationDiagnosticState next =
        await ref.read(notificationServiceProvider).diagnose();
    state = AsyncValue<NotificationDiagnosticState>.data(next);
    return next;
  }

  Future<NotificationDiagnosticState> requestPermissions() async {
    final NotificationDiagnosticState next = await ref
        .read(notificationServiceProvider)
        .requestPermissionsAndDiagnose();
    state = AsyncValue<NotificationDiagnosticState>.data(next);
    return next;
  }

  Future<bool> openBatteryOptimizationSettings() {
    return ref
        .read(notificationServiceProvider)
        .openBatteryOptimizationSettings();
  }
}
