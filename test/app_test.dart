import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/app.dart';

void main() {
  testWidgets(
    'l’app démarre sur Calcul rapide et navigue entre les 5 onglets',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: StockFripeApp()));
      await tester.pumpAndSettle();

      // L'accueil affiche l'écran Calcul rapide (étape 2 livrée).
      expect(find.text('Calcul rapide'), findsWidgets);
      expect(find.text('Prix d’achat'), findsOneWidget);

      // Chaque onglet affiche son écran.
      final onglets = <String, String>{
        'Stock': 'Arrive à l’étape 3',
        'Ventes': 'Arrive à l’étape 3',
        'Bilan': 'Arrive à l’étape 4',
        'Réglages': 'Arrive à l’étape 5',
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
    },
  );

  test('sans paramètre d’URL, le thème suit le système', () {
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    expect(conteneur.read(themeModeProvider).name, 'system');
  });
}
