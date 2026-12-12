import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';
import 'package:stockfripe/core/data/database.dart';

import '../../helpers.dart';

void main() {
  testWidgets('le tableau de bord affiche les indicateurs après une vente',
      (tester) async {
    final base = baseEnMemoire();

    // Un article acheté 20 € le 1er, vendu 45 € (5 € de frais) aujourd'hui.
    final id = await base.ajouterArticle(
      ArticlesCompanion(
        nom: const Value('Veste Carhartt'),
        categorie: const Value('Vêtements'),
        prixAchat: const Value(20),
        dateAchat: Value(DateTime.now().subtract(const Duration(days: 10))),
      ),
    );
    await base.marquerVendu(
      articleId: id,
      prixReel: 45,
      dateVente: DateTime.now(),
      fraisReels: 5,
      plateforme: 'Vinted',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: surchargesTest(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bilan'));
    await tester.pumpAndSettle();

    // Marge = 45 − 20 − 5 = 20 €.
    final beneficeMois =
        tester.widget<Text>(find.byKey(const Key('ind_benefice_mois')));
    expect(beneficeMois.data, contains('20,00'));
    final vendus = tester.widget<Text>(find.byKey(const Key('ind_vendus')));
    expect(vendus.data, '1');
    final delai = tester.widget<Text>(find.byKey(const Key('ind_delai')));
    expect(delai.data, '10 j');
    await tester.scrollUntilVisible(
      find.byKey(const Key('graphique_benefices')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('graphique_benefices')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('categorie_Vêtements')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Vêtements'), findsOneWidget);

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
