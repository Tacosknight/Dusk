import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Constantes de canaux Android et générateurs d'IDs déterministes.
abstract final class NotificationChannels {
  /// Canal haute priorité (anti-Doze) pour les rappels de traitement de fond.
  static const String preventiveChannelId = 'dusk_preventive_reminders';
  static const String preventiveChannelName = 'Rappels traitement de fond';
  static const String preventiveChannelDescription =
      'Rappels quotidiens critiques pour vos traitements de fond.';

  /// Canal discret pour les alertes uniques de renouvellement de stock.
  static const String stockChannelId = 'dusk_stock_alerts';
  static const String stockChannelName = 'Alertes de stock';
  static const String stockChannelDescription =
      'Alerte unique lorsqu\'un traitement atteint le seuil de renouvellement.';

  /// Canal silencieux pour la notification permanente d'accès rapide 1-Tap.
  static const String quickCrisisChannelId = 'dusk_quick_crisis';
  static const String quickCrisisChannelName = 'Raccourci crise (permanent)';
  static const String quickCrisisChannelDescription =
      'Notification discrète persistante pour déclarer une crise depuis n\'importe quelle application.';

  /// Action et ID dédiés à la notification permanente 1-Tap.
  static const String quickCrisisActionId = 'dusk_action_declare_crisis';
  static const int quickCrisisNotificationId = 900001;
  static const int crisisConfirmationNotificationId = 900002;

  /// Nombre maximal de créneaux quotidiens gérés par médicament.
  static const int maxSlotsPerMedication = 16;

  static const int _preventiveIdBase = 100000;
  static const int _preventiveIdStride = 100;
  static const int _lowStockIdBase = 2000000;

  static const AndroidNotificationChannel preventiveAndroidChannel =
      AndroidNotificationChannel(
    preventiveChannelId,
    preventiveChannelName,
    description: preventiveChannelDescription,
    importance: Importance.high,
  );

  static const AndroidNotificationChannel stockAndroidChannel =
      AndroidNotificationChannel(
    stockChannelId,
    stockChannelName,
    description: stockChannelDescription,
    importance: Importance.defaultImportance,
  );

  static const AndroidNotificationChannel quickCrisisAndroidChannel =
      AndroidNotificationChannel(
    quickCrisisChannelId,
    quickCrisisChannelName,
    description: quickCrisisChannelDescription,
    importance: Importance.low,
    playSound: false,
    enableVibration: false,
  );

  /// ID déterministe pour un créneau donné d'un traitement de fond.
  static int preventiveReminderId(int medicationId, int slotIndex) {
    assert(slotIndex >= 0 && slotIndex < maxSlotsPerMedication);
    return _preventiveIdBase + (medicationId * _preventiveIdStride) + slotIndex;
  }

  /// ID déterministe pour l'alerte de stock bas d'un médicament (plage disjointe).
  static int lowStockAlertId(int medicationId) {
    return _lowStockIdBase + medicationId;
  }

  /// Parse un créneau au format `"HH:mm"` (retourne `null` si invalide).
  static ({int hour, int minute})? parseSlotTime(String rawSlot) {
    final List<String> parts = rawSlot.trim().split(':');
    if (parts.length != 2) {
      return null;
    }
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }
    return (hour: hour, minute: minute);
  }
}
