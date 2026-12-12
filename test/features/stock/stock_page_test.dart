import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';

import '../../helpers.dart';

void main() {
  Future<void> lancerApp(WidgetTester tester, dynamic base) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: surchargesTest(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
  }

  testWidgets('ajouter un article depuis le formulaire', (tester) async {
    final base = baseEnMemoire();
    // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
    await lancerApp(tester, base);
    expect(find.text('Aucun article'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bouton_nouvel_article')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('article_nom')), 'Veste en jean');
    await tester.enterText(
        find.byKey(const Key('article_prix_achat')), '8');
    await tester.scrollUntilVisible(
      find.byKey(const Key('article_enregistrer')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('article_enregistrer')));
    await tester.pumpAndSettle();

    expect(find.text('Veste en jean'), findsOneWidget);
    expect(find.text('Aucun article'), findsNothing);

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('marquer un article vendu affiche la marge dans Ventes',
      (tester) async {
    final base = baseEnMemoire();
    // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
    await lancerApp(tester, base);

    await tester.tap(find.byKey(const Key('bouton_nouvel_article')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('article_nom')), 'Console rétro');
    await tester.enterText(find.byKey(const Key('article_prix_achat')), '25');
    await tester.scrollUntilVisible(
      find.byKey(const Key('article_enregistrer')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('article_enregistrer')));
    await tester.pumpAndSettle();

    // Ouvrir les actions de l'article puis « Marquer vendu ».
    await tester.tap(find.text('Console rétro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_marquer_vendu')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('vente_prix_reel')), '45');
    await tester.enterText(find.byKey(const Key('vente_frais_reels')), '5');
    await tester.tap(find.byKey(const Key('confirmer_vente')));
    await tester.pumpAndSettle();

    // La vente apparaît dans l'onglet Ventes avec sa marge réelle :
    // 45 − 25 − 5 = 15 €.
    await tester.tap(find.text('Ventes'));
    await tester.pumpAndSettle();
    expect(find.text('Console rétro'), findsOneWidget);
    expect(find.textContaining('15,00'), findsOneWidget);

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
