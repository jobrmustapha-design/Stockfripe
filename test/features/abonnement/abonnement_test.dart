import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockfripe/app.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/abonnement/application/abonnement_providers.dart';
import 'package:stockfripe/features/abonnement/application/faux_service_abonnement.dart';
import 'package:stockfripe/features/abonnement/domain/abonnement.dart';

import '../../helpers.dart';

void main() {
  group('FauxServiceAbonnement', () {
    test('propose 2 produits avec prix fournis par le service', () async {
      SharedPreferences.setMockInitialValues({});
      final service = FauxServiceAbonnement(
        await SharedPreferences.getInstance(),
      );
      final produits = await service.produits();
      expect(produits.length, 2);
      expect(produits.map((p) => p.prixFormate),
          containsAll(['4,99 €', '39,99 €']));
      expect(produits.every((p) => p.essaiJours > 0), isTrue);
    });

    test('achat puis restauration, état persisté', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = FauxServiceAbonnement(prefs);

      expect(await service.estPremium(), isFalse);
      await service.acheter('premium_mensuel');
      expect(await service.estPremium(), isTrue);

      // Un nouveau service (même stockage) retrouve l'état : restauration.
      final nouveau = FauxServiceAbonnement(prefs);
      expect(await nouveau.estPremium(), isTrue);

      // Produit inconnu : erreur, pas d'achat.
      expect(() => service.acheter('inconnu'), throwsA(isA<ArgumentError>()));
    });
  });

  group('plafond gratuit', () {
    test('peutAjouterArticle : 20 actifs max en gratuit, illimité en premium',
        () {
      expect(peutAjouterArticle(false, 0), isTrue);
      expect(peutAjouterArticle(false, 19), isTrue);
      expect(peutAjouterArticle(false, 20), isFalse);
      expect(peutAjouterArticle(true, 200), isTrue);
    });
  });

  testWidgets('paywall : prix affichés, achat active Premium', (tester) async {
    final base = baseEnMemoire();
    await tester.pumpWidget(
      ProviderScope(
        overrides: await surchargesAvecPrefs(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Aller au paywall via Réglages.
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    // Construire la tuile (liste paresseuse) puis la centrer avant le tap.
    await tester.scrollUntilVisible(
      find.byKey(const Key('tuile_abonnement')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('tuile_abonnement')));
    await tester.pumpAndSettle();
    expect(find.text('Version gratuite'), findsOneWidget);
    await tester.tap(find.text('Version gratuite'));
    await tester.pumpAndSettle();

    // Les produits et prix viennent du fournisseur.
    expect(find.text('Premium mensuel'), findsOneWidget);
    expect(find.textContaining('4,99 €'), findsOneWidget);
    expect(find.textContaining('39,99 €'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Restaurer mes achats'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Restaurer mes achats'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('acheter_premium_annuel')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const Key('acheter_premium_annuel')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('acheter_premium_annuel')));
    await tester.pumpAndSettle();

    // Retour réglages : statut Premium (tuile reconstruite par défilement).
    await tester.scrollUntilVisible(
      find.byKey(const Key('tuile_abonnement')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Premium actif'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('au plafond de 20 articles, l’ajout mène au paywall',
      (tester) async {
    final base = baseEnMemoire();
    for (var i = 1; i <= plafondArticlesGratuits; i++) {
      await base.ajouterArticle(
        ArticlesCompanion(
          nom: Value('Article $i'),
          prixAchat: const Value(5),
          dateAchat: Value(DateTime(2026, 12, 1)),
        ),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: await surchargesAvecPrefs(base),
        child: const StockFripeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bouton_nouvel_article')));
    await tester.pumpAndSettle();

    // Pas de formulaire : le paywall s'affiche.
    expect(find.text('Passez à Premium'), findsOneWidget);
    expect(find.byKey(const Key('article_nom')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
