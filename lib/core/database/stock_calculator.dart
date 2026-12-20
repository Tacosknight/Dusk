import 'dart:math' as math;

/// Utilitaires purs pour les calculs de stock décimaux (ex: demi-comprimés 0.5).
abstract final class StockCalculator {
  static const double _precisionFactor = 10000;

  /// Arrondit à 4 décimales pour éliminer les imprécisions IEEE-754.
  static double roundStock(double value) {
    return (value * _precisionFactor).round() / _precisionFactor;
  }

  /// Calcule la déduction réelle et le nouveau stock (toujours >= 0).
  ///
  /// Retourne `stockDeducted` afin de garantir un Undo 100 % réversible,
  /// même lorsque la dose demandée dépasse le stock restant en fin de boîte.
  static ({double stockDeducted, double newStock}) computeDeduction({
    required double currentStock,
    required double requestedDose,
  }) {
    final double normalizedCurrent = math.max(0.0, roundStock(currentStock));
    final double normalizedDose = math.max(0.0, roundStock(requestedDose));
    final double stockDeducted = roundStock(
      math.min(normalizedCurrent, normalizedDose),
    );
    final double newStock = roundStock(
      math.max(0.0, normalizedCurrent - stockDeducted),
    );
    return (stockDeducted: stockDeducted, newStock: newStock);
  }

  /// Restaure le stock lors d'un Undo ou de la suppression d'une prise liée.
  static double computeRestoration({
    required double currentStock,
    required double stockDeducted,
  }) {
    return roundStock(
      math.max(0.0, currentStock) + math.max(0.0, stockDeducted),
    );
  }

  /// Indique si une alerte locale unique de renouvellement doit être émise.
  static bool shouldNotifyLowStock({
    required double newStock,
    required int refillThreshold,
    required bool alreadySent,
  }) {
    return roundStock(newStock) <= refillThreshold && !alreadySent;
  }
}
