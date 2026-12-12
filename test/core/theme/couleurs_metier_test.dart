import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/core/theme/app_theme.dart';
import 'package:stockfripe/core/theme/app_tokens.dart';
import 'package:stockfripe/core/theme/couleur_accent.dart';
import 'package:stockfripe/core/theme/couleurs_metier.dart';

/// Rapport de contraste WCAG entre deux couleurs (1 à 21).
double contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final clair = la > lb ? la : lb;
  final sombre = la > lb ? lb : la;
  return (clair + 0.05) / (sombre + 0.05);
}

Future<CouleursMetier> lire(WidgetTester tester, ThemeData theme) async {
  late CouleursMetier couleurs;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          couleurs = CouleursMetier.de(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return couleurs;
}

void main() {
  for (final nuance in NuanceBleue.values) {
    for (final sombre in [false, true]) {
      final mode = sombre ? 'sombre' : 'clair';

      testWidgets('couleurs métier AA : ${nuance.name}, mode $mode', (
        tester,
      ) async {
        final theme = sombre ? AppTheme.sombre(nuance) : AppTheme.clair(nuance);
        final couleurs = await lire(tester, theme);
        final surface = theme.colorScheme.surface;

        // Texte : AA (≥ 4,5) sur la surface des cartes.
        expect(contraste(couleurs.succes, surface), greaterThanOrEqualTo(4.5));
        expect(contraste(couleurs.danger, surface), greaterThanOrEqualTo(4.5));
        expect(contraste(couleurs.alerte, surface), greaterThanOrEqualTo(4.5));

        // Éléments graphiques : ≥ 3 (WCAG 1.4.11).
        for (final c in couleurs.palette) {
          expect(contraste(c, surface), greaterThanOrEqualTo(3));
        }
      });
    }
  }

  group('carte héros du bilan', () {
    test('textes lisibles (≥ 4,5) sur les pastilles sombres, même au bout '
        'indigo clair du dégradé', () {
      final pastille = Color.alphaBlend(
        AppTokens.foretProfond.withValues(alpha: 0.70),
        AppTokens.indigoTransition,
      );
      for (final texte in [
        AppTokens.limeAccent,
        AppTokens.creme,
        AppTokens.rougeSurHeros,
      ]) {
        expect(contraste(texte, pastille), greaterThanOrEqualTo(4.5));
      }
    });
  });
}
