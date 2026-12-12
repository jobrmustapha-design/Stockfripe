import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';

void main() {
  testWidgets('saisie rapide : la marge se calcule en direct', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StockFripeApp()));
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
    final pct =
        tester.widget<Text>(find.byKey(const Key('resultat_marge_pct')));
    expect(pct.data, contains('60,0'));
    final roi = tester.widget<Text>(find.byKey(const Key('resultat_roi')));
    expect(roi.data, contains('150,0'));
  });

  testWidgets('la modification des frais de plateforme change le résultat',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StockFripeApp()));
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
    await tester.tap(find.byKey(const Key('editeur_profil')));
    await tester.pumpAndSettle();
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
  });

  testWidgets('l’avertissement sur les frais variables est affiché',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StockFripeApp()));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('frais de plateforme changent'),
      findsOneWidget,
    );
  });
}
