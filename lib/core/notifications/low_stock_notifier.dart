import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/database.dart';
import 'notification_providers.dart';

part 'low_stock_notifier.g.dart';

/// Port abstrait permettant de déclencher une notification locale unique
/// lorsque le stock d'un médicament passe sous ou au seuil de renouvellement.
abstract interface class LowStockNotifier {
  Future<void> showLowStockAlert(Medication medication);
}

/// Implémentation neutre (utile pour les tests unitaires sans canal natif).
class NoopLowStockNotifier implements LowStockNotifier {
  const NoopLowStockNotifier();

  @override
  Future<void> showLowStockAlert(Medication medication) async {}
}

/// Branché sur `NotificationService` en production, surcouchable en test.
@Riverpod(keepAlive: true)
LowStockNotifier lowStockNotifier(Ref ref) {
  return ref.watch(notificationServiceProvider);
}
