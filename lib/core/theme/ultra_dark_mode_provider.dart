import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mode Crise Ultra-Sombre (atténue les zones secondaires à 65 % d'opacité).
class UltraDarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final NotifierProvider<UltraDarkModeNotifier, bool> ultraDarkModeProvider =
    NotifierProvider<UltraDarkModeNotifier, bool>(UltraDarkModeNotifier.new);
