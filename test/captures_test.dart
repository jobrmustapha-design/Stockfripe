// Harnais de captures design pro (étape 18) : régénère les captures
// docs/screenshots/*.png avec des données de démonstration réalistes.
//
// Régénération :
//   flutter test test/captures_test.dart --update-goldens \
//     --dart-define=CAPTURES=true
//
// Sans le dart-define, ce test est ignoré (la CI ne compare pas les
// goldens, sensibles aux polices de la machine).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show loadFontFromList;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockfripe/app.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/core/data/providers.dart';
import 'package:stockfripe/features/onboarding/domain/onboarding.dart';
import 'package:stockfripe/features/reglages/application/theme_prefs_provider.dart';

import 'helpers.dart';

const _actif = bool.fromEnvironment('CAPTURES');

Future<BaseDeDonnees> _baseDemo() async {
  final base = baseEnMemoire();
  final maintenant = DateTime.now();
  final articles = <(String, String, double, double, String, int)>[
    // nom, catégorie, prix achat, prix visé, plateforme, jours d'ancienneté
    ('Veste en jean Levi\'s', 'Vêtements', 8, 35, 'Vinted', 12),
    ('Console rétro + 2 manettes', 'High-tech', 25, 79, 'Leboncoin', 6),
    ('Sac cuir vintage', 'Accessoires', 12, 45, 'Vestiaire Collective', 34),
    ('Sneakers édition limitée', 'Chaussures', 30, 95, 'Vinted', 3),
    ('Lampe design années 70', 'Maison', 15, 60, 'Leboncoin', 48),
    ('Montre mécanique', 'Accessoires', 40, 120, 'eBay', 9),
  ];
  for (final (nom, categorie, achat, vise, plateforme, jours) in articles) {
    await base.ajouterArticle(
      ArticlesCompanion(
        nom: Value(nom),
        categorie: Value(categorie),
        prixAchat: Value(achat),
        prixVenteVise: Value(vise),
        plateforme: Value(plateforme),
        statut: const Value('en_vente'),
        dateAchat: Value(maintenant.subtract(Duration(days: jours))),
      ),
    );
  }
  final vendus = <(String, String, double, double, double, String, int)>[
    ('Manteau laine camel', 'Vêtements', 10, 42, 2.1, 'Vinted', 4),
    ('Appareil photo argentique', 'High-tech', 35, 110, 5.5, 'eBay', 9),
    ('Fauteuil club cuir', 'Maison', 45, 150, 0, 'Leboncoin', 15),
  ];
  for (final (nom, categorie, achat, prix, frais, plateforme, jours)
      in vendus) {
    final id = await base.ajouterArticle(
      ArticlesCompanion(
        nom: Value(nom),
        categorie: Value(categorie),
        prixAchat: Value(achat),
        plateforme: Value(plateforme),
        dateAchat:
            Value(maintenant.subtract(Duration(days: jours + 14))),
      ),
    );
    await base.marquerVendu(
      articleId: id,
      prixReel: prix,
      dateVente: maintenant.subtract(Duration(days: jours)),
      fraisReels: frais,
      plateforme: plateforme,
    );
  }
  return base;
}

Future<void> _chargerPolice() async {
  // Vraie police Roboto du SDK Flutter (sinon police de test Ahem,
  // illisible sur les captures).
  final racine = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/workspace/.sdk/flutter';
  final dossier = '$racine/bin/cache/artifacts/material_fonts';
  // Noto Sans (toutes graisses) enregistré sous « Roboto » : les
  // Roboto du SDK ne couvrent pas w600/w700 en test golden.
  for (final fichier in [
    'NotoSans-Light.ttf',
    'NotoSans-Regular.ttf',
    'NotoSans-Medium.ttf',
    'NotoSans-SemiBold.ttf',
    'NotoSans-Bold.ttf',
    'NotoSans-Black.ttf',
  ]) {
    final chemin = '/usr/share/fonts/truetype/noto/$fichier';
    if (!File(chemin).existsSync()) continue;
    final octets = await File(chemin).readAsBytes();
    await loadFontFromList(octets, fontFamily: 'Roboto');
    await loadFontFromList(octets, fontFamily: 'packages/material_ui/Roboto');
    final chargeur = FontLoader('Roboto')
      ..addFont(Future.value(ByteData.view(octets.buffer)));
    await chargeur.load();
  }
  final icones = FontLoader('MaterialIcons');
  final octetsIcones =
      await File('$dossier/MaterialIcons-Regular.otf').readAsBytes();
  icones.addFont(Future.value(ByteData.view(octetsIcones.buffer)));
  await icones.load();
}

void main() {
  setUpAll(_chargerPolice);
  for (final sombre in [false, true]) {
    final suffixe = sombre ? 'sombre' : 'clair';
    testWidgets(
      'captures $suffixe',
      (tester) async {
        tester.view.physicalSize = const Size(780, 1688);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({
          cleOnboardingVu: true,
          'theme': sombre ? 'sombre' : 'clair',
        });
        final prefs = await SharedPreferences.getInstance();
        final base = await _baseDemo();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              baseDeDonneesProvider.overrideWithValue(base),
              sharedPrefsProvider.overrideWithValue(prefs),
            ],
            child: const StockFripeApp(),
          ),
        );
        await tester.pumpAndSettle();

        Future<void> capture(String nom) async {
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(StockFripeApp),
            matchesGoldenFile('../docs/screenshots/${nom}_$suffixe.png'),
          );
        }

        Future<void> onglet(String libelle) async {
          await tester.tap(find.text(libelle).last);
          await tester.pumpAndSettle();
        }

        await capture('accueil');
        await onglet('Stock');
        await capture('stock');
        await tester.tap(find.byKey(const Key('bouton_nouvel_article')));
        await tester.pumpAndSettle();
        await capture('article_form');
        await tester.tap(find.byIcon(Icons.arrow_back).first);
        await tester.pumpAndSettle();
        await onglet('Ventes');
        await capture('ventes');
        await onglet('Bilan');
        await capture('bilan');
        await onglet('Réglages');
        await capture('reglages');
        await tester.scrollUntilVisible(
          find.byKey(const Key('tuile_abonnement')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.byKey(const Key('tuile_abonnement')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tuile_abonnement')));
        await tester.pumpAndSettle();
        await capture('paywall');

        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
      skip: !_actif,
    );
  }
}
