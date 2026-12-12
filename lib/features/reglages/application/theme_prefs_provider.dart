import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Instance SharedPreferences, surchargée dans `main` et dans les tests.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider non surchargé'),
);

const _cleTheme = 'theme';

/// Mode de thème choisi par l'utilisateur, persisté.
///
/// Priorité : paramètre d'URL `?theme=` (captures/QA) > choix persisté >
/// système.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final parametre = Uri.base.queryParameters['theme'];
    if (parametre == 'clair') return ThemeMode.light;
    if (parametre == 'sombre') return ThemeMode.dark;
    try {
      final valeur =
          ref.read(sharedPrefsProvider).getString(_cleTheme);
      return switch (valeur) {
        'clair' => ThemeMode.light,
        'sombre' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      // SharedPreferences non disponible (certains tests) : système.
      return ThemeMode.system;
    }
  }

  /// Persiste et applique un choix de thème.
  Future<void> choisir(ThemeMode mode) async {
    state = mode;
    final valeur = switch (mode) {
      ThemeMode.light => 'clair',
      ThemeMode.dark => 'sombre',
      ThemeMode.system => 'systeme',
    };
    try {
      await ref.read(sharedPrefsProvider).setString(_cleTheme, valeur);
    } catch (_) {
      // Pas de stockage (tests) : le choix reste en mémoire.
    }
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
