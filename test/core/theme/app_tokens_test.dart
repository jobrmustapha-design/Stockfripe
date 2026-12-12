import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/core/theme/app_theme.dart';
import 'package:stockfripe/core/theme/app_tokens.dart';

/// Rapport de contraste WCAG entre deux couleurs (1 à 21).
double contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final clair = la > lb ? la : lb;
  final sombre = la > lb ? lb : la;
  return (clair + 0.05) / (sombre + 0.05);
}

void main() {
  group('accessibilité des thèmes', () {
    test('contraste primaire / encre ≥ 4,5 en mode clair', () {
      final theme = AppTheme.clair();
      expect(
        contraste(theme.colorScheme.primary, theme.colorScheme.onPrimary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('contraste primaire / encre ≥ 4,5 en mode sombre', () {
      final theme = AppTheme.sombre();
      expect(
        contraste(theme.colorScheme.primary, theme.colorScheme.onPrimary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('contraste texte / fond ≥ 7 en mode clair', () {
      final theme = AppTheme.clair();
      expect(
        contraste(
          theme.colorScheme.onSurface,
          theme.scaffoldBackgroundColor,
        ),
        greaterThanOrEqualTo(7),
      );
    });

    test('contraste texte / fond ≥ 7 en mode sombre', () {
      final theme = AppTheme.sombre();
      expect(
        contraste(
          theme.colorScheme.onSurface,
          theme.scaffoldBackgroundColor,
        ),
        greaterThanOrEqualTo(7),
      );
    });

    test('contraste icône active / pastille ≥ 4,5 en mode clair', () {
      final theme = AppTheme.clair();
      final nav = theme.navigationBarTheme;
      final icone = nav.iconTheme!.resolve({WidgetState.selected})!;
      expect(
        contraste(icone.color!, nav.indicatorColor!),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('contraste icône active / pastille ≥ 4,5 en mode sombre', () {
      final theme = AppTheme.sombre();
      final nav = theme.navigationBarTheme;
      final icone = nav.iconTheme!.resolve({WidgetState.selected})!;
      expect(
        contraste(icone.color!, nav.indicatorColor!),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('les deux thèmes sont cohérents avec leur luminosité', () {
      expect(AppTheme.clair().brightness, Brightness.light);
      expect(AppTheme.sombre().brightness, Brightness.dark);
    });
  });

  group('tokens', () {
    test('cible tactile minimale de 48 dp', () {
      expect(AppTokens.cibleTactileMin, greaterThanOrEqualTo(48));
    });

    test('les espacements sont des multiples de 4', () {
      const espacements = [
        AppTokens.espaceXs,
        AppTokens.espaceS,
        AppTokens.espaceM,
        AppTokens.espaceL,
        AppTokens.espaceXl,
        AppTokens.espaceXxl,
      ];
      for (final e in espacements) {
        expect(e % 4, 0, reason: 'espacement $e non multiple de 4');
      }
    });
  });
}
