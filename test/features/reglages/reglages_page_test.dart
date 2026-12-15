import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/app.dart';

import '../../helpers.dart';

void main() {
  testWidgets('modifier un profil de frais depuis Réglages', (tester) async {
    final base = baseEnMemoire();
    await tester.pumpWidget(
      ProviderScope(
        overrides: surchargesTest(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    // Le hub Réglages mène à la page dédiée aux frais par plateforme.
    await tester.scrollUntilVisible(
      find.byKey(const Key('tuile_frais')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('tuile_frais')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tuile_frais')));
    await tester.pumpAndSettle();
    expect(find.text('Frais par plateforme'), findsOneWidget);

    // Ouvrir le profil Vinted et saisir 10 % + 0,70 €.
    await tester.tap(find.byKey(const Key('profil_Vinted')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profil_taux')), '10');
    await tester.enterText(find.byKey(const Key('profil_fixe')), '0,70');
    await tester.tap(find.byKey(const Key('profil_enregistrer')));
    await tester.pumpAndSettle();

    // Le sous-titre du profil reflète les nouveaux frais.
    expect(find.textContaining('10,0 %'), findsOneWidget);

    // Et le calcul rapide les applique : 30 € vendus, 10 € d'achat,
    // frais = 10 % × 30 + 0,70 = 3,70 € → marge 16,30 €.
    await tester.tap(find.text('Calcul'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('champ_prix_achat')), '10');
    await tester.enterText(find.byKey(const Key('champ_prix_vente')), '30');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('resultat_marge')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final marge = tester.widget<Text>(find.byKey(const Key('resultat_marge')));
    expect(marge.data, contains('16,30'));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('le choix de thème est proposé dans Réglages', (tester) async {
    final base = baseEnMemoire();
    await tester.pumpWidget(
      ProviderScope(
        overrides: surchargesTest(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    // Apparence : page dédiée, accessible depuis le hub.
    await tester.scrollUntilVisible(
      find.byKey(const Key('tuile_apparence')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('tuile_apparence')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('choix_theme')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('choix_theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
