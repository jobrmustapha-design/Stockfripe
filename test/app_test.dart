import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/reglages/application/theme_prefs_provider.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'l’app démarre sur Calcul rapide et navigue entre les 5 onglets',
    (tester) async {
      final base = baseEnMemoire();
      // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
      await tester.pumpWidget(
        ProviderScope(
          overrides: surchargesTest(base),
          child: const StockFripeApp(),
        ),
      );
      await tester.pumpAndSettle();

      // L'accueil affiche l'écran Calcul rapide (étape 2 livrée).
      expect(find.text('Calcul rapide'), findsWidgets);
      expect(find.text('Prix d’achat'), findsOneWidget);

      // Chaque onglet affiche son écran.
      final onglets = <String, String>{
        'Stock': 'Aucun article',
        'Ventes': 'Aucune vente',
        'Bilan': 'Bénéfice du mois',
        'Réglages': 'Frais par plateforme',
      };
      for (final entree in onglets.entries) {
        await tester.tap(find.text(entree.key));
        await tester.pumpAndSettle();
        expect(find.text(entree.value), findsOneWidget);
      }

      // Retour à l'accueil.
      await tester.tap(find.text('Calcul'));
      await tester.pumpAndSettle();
      expect(find.text('Calcul rapide'), findsWidgets);

      // Démonter l'arbre et laisser les minuteurs Drift s'achever.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  test('sans paramètre d’URL, le thème suit le système', () {
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    expect(conteneur.read(themeModeProvider).name, 'system');
  });

  test('les statuts ont des codes stables et un libellé français', () {
    expect(StatutArticle.depuisCode('en_stock'), StatutArticle.enStock);
    expect(StatutArticle.depuisCode('vendu'), StatutArticle.vendu);
    expect(StatutArticle.depuisCode('inconnu'), StatutArticle.enStock);
    expect(StatutArticle.enVente.libelle, 'En vente');
  });
}
