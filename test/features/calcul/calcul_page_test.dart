import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';

import '../../helpers.dart';

void main() {
  testWidgets('saisie rapide : la marge se calcule en direct', (tester) async {
    final base = baseEnMemoire();
    // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
    await tester.pumpWidget(
      ProviderScope(
        overrides: await surchargesAvecPrefs(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('champ_prix_achat')), '10');
    await tester.enterText(find.byKey(const Key('champ_prix_vente')), '25');
    await tester.pumpAndSettle();

    // La carte de résultat est plus bas dans la liste : faire défiler.
    await tester.scrollUntilVisible(
      find.byKey(const Key('resultat_marge')),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    // Marge nette 15,00 €, marge 60,0 %, ROI 150,0 % (profils à 0 par défaut).
    expect(find.byKey(const Key('resultat_marge')), findsOneWidget);
    final marge = tester.widget<Text>(find.byKey(const Key('resultat_marge')));
    expect(marge.data, contains('15,00'));
    final pct = tester.widget<Text>(
      find.byKey(const Key('resultat_marge_pct')),
    );
    expect(pct.data, contains('60,0'));
    final roi = tester.widget<Text>(find.byKey(const Key('resultat_roi')));
    expect(roi.data, contains('150,0'));

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('la modification des frais de plateforme change le résultat', (
    tester,
  ) async {
    final base = baseEnMemoire();
    // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
    await tester.pumpWidget(
      ProviderScope(
        overrides: await surchargesAvecPrefs(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('champ_prix_achat')), '10');
    await tester.enterText(find.byKey(const Key('champ_prix_vente')), '30');
    await tester.pumpAndSettle();

    // Ouvrir l'éditeur de frais et saisir 10 %.
    await tester.scrollUntilVisible(
      find.byKey(const Key('editeur_profil')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('editeur_profil')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('editeur_profil')));
    await tester.pumpAndSettle();
    // Le bandeau de marge en direct réduit la zone visible : on fait défiler
    // jusqu'au champ avant de le chercher (les finders ignorent ce qui est
    // sous la ligne de flottaison).
    await tester.scrollUntilVisible(
      find.byKey(const Key('champ_taux')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('champ_taux')), '10');
    await tester.pumpAndSettle();

    // Frais plateforme = 10 % × 30 = 3 € ; marge = 30 − 10 − 3 = 17 €.
    await tester.scrollUntilVisible(
      find.byKey(const Key('resultat_marge')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final marge = tester.widget<Text>(find.byKey(const Key('resultat_marge')));
    expect(marge.data, contains('17,00'));

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('l’avertissement sur les frais variables est affiché', (
    tester,
  ) async {
    final base = baseEnMemoire();
    // Base en mémoire : pas de fermeture explicite dans les tests de
    // widgets (les flux Drift peuvent émettre pendant la fermeture).
    await tester.pumpWidget(
      ProviderScope(
        overrides: await surchargesAvecPrefs(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();
    // L'avertissement est sous le formulaire de saisie : défiler jusqu'à lui.
    await tester.scrollUntilVisible(
      find.textContaining('frais de plateforme changent'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('frais de plateforme changent'), findsOneWidget);

    // Démonter l'arbre et laisser les minuteurs Drift s'achever.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
