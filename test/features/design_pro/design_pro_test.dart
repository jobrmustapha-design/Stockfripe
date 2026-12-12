import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/core/theme/app_theme.dart';
import 'package:stockfripe/core/theme/app_tokens.dart';
import 'package:stockfripe/core/widgets/design_pro.dart';

double _luminance(Color c) {
  double canal(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * canal(c.r) + 0.7152 * canal(c.g) + 0.0722 * canal(c.b);
}

double _contraste(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final haut = math.max(la, lb);
  final bas = math.min(la, lb);
  return (haut + 0.05) / (bas + 0.05);
}

void main() {
  group('design pro v2.0 (étape 18)', () {
    test('contrastes AA des tokens signature', () {
      // Texte crème sur les fonds héros.
      expect(
        _contraste(AppTokens.creme, AppTokens.nuitProfonde),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contraste(AppTokens.creme, AppTokens.foretProfond),
        greaterThanOrEqualTo(4.5),
      );
      // Cyan électrique lisible sur bleu nuit (chiffres héros).
      expect(
        _contraste(AppTokens.cyanElectrique, AppTokens.nuitProfonde),
        greaterThanOrEqualTo(4.5),
      );
      // Encre claire/sombre sur fonds.
      expect(
        _contraste(AppTokens.encreClaire, AppTokens.fondClair),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contraste(AppTokens.encreSombre, AppTokens.fondSombre),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contraste(AppTokens.encreSombre, AppTokens.surfaceNuit),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('thèmes clair/sombre : police explicite et surfaces bleutées', () {
      for (final theme in [AppTheme.clair(), AppTheme.sombre()]) {
        expect(theme.textTheme.bodyMedium?.fontFamily, 'Roboto');
        expect(theme.chipTheme.labelStyle?.fontFamily, 'Roboto');
        // Plus aucun reste vert dans le schéma.
        final scheme = theme.colorScheme;
        for (final couleur in [
          scheme.surfaceContainerHighest,
          scheme.outline,
          scheme.outlineVariant,
        ]) {
          expect(couleur.b, greaterThan(couleur.g));
        }
      }
    });

    testWidgets('état vide illustré avec action', (tester) async {
      var tape = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clair(),
          home: Scaffold(
            body: EtatVideIllustre(
              icone: Icons.inventory_2_outlined,
              titre: 'Aucun article',
              message: 'Ajoutez votre premier article.',
              actionLibelle: 'Ajouter un article',
              onAction: () => tape = true,
            ),
          ),
        ),
      );
      expect(find.text('Aucun article'), findsOneWidget);
      await tester.tap(find.text('Ajouter un article'));
      expect(tape, isTrue);
    });

    testWidgets('squelette et carte héros sans animation', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.sombre(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: [
                  CarteHero(child: Text('Bénéfice du mois')),
                  SqueletteChargement(lignes: 2),
                  PastilleTendance(pourcentage: 12.5),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bénéfice du mois'), findsOneWidget);
      expect(find.text('+12,5 %'), findsOneWidget);
    });
  });
}
