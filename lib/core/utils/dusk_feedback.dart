import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/dusk_theme.dart';

/// Retours sensoriels calmes et unifiés (vibrations haptiques + SnackBar AMOLED).
abstract final class DuskFeedback {
  /// Vibration légère (bascule, annulation, retrait) — non bloquante.
  static void light() => unawaited(HapticFeedback.lightImpact());

  /// Vibration franche (enregistrement, prise validée, crise 1-Tap, suppression)
  /// — non bloquante pour ne jamais retarder la transaction SQLite.
  static void medium() => unawaited(HapticFeedback.mediumImpact());

  /// Clic discret (changement d'onglet, curseur d'intensité, choix de pilule).
  static void selection() => unawaited(HapticFeedback.selectionClick());

  /// Affiche une notification flottante sobre et lisible sur fond AMOLED.
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isWarmAccent = false,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    final Color accentColor =
        isWarmAccent ? DuskColors.primary : DuskColors.secondary;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          backgroundColor: DuskColors.surfaceContainerHigh,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: accentColor.withValues(alpha: 0.6)),
          ),
          content: Row(
            children: <Widget>[
              Icon(
                isWarmAccent
                    ? Icons.info_outline
                    : Icons.check_circle_outline,
                size: 18,
                color: accentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: DuskColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: DuskColors.primary,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
