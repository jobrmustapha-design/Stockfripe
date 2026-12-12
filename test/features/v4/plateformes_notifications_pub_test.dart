import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/notifications/domain/notification_locale.dart';
import 'package:stockfripe/features/plateformes/domain/plateforme.dart';
import 'package:stockfripe/features/publicite/domain/publicite.dart';

void main() {
  group('plateformes (étape 13)', () {
    test('le catalogue pré-inséré couvre les plateformes connues', () {
      final noms = cataloguePlateformes.map((p) => p.nom).toSet();
      expect(
        noms,
        containsAll([
          'Vinted',
          'Leboncoin',
          'eBay',
          'Vestiaire Collective',
          'Depop',
          'Etsy',
          'Amazon',
          'Facebook Marketplace',
          'Rakuten',
          'Back Market',
          'Cdiscount',
          'Autre / en main propre',
        ]),
      );
      // Badges originaux : initiales et couleurs propres à chacune.
      for (final p in cataloguePlateformes) {
        expect(p.initiales, isNotEmpty);
        expect(p.personnalisee, isFalse);
        expect(p.active, isTrue);
      }
    });

    test('initiales automatiques', () {
      expect(initialesDepuisNom('Vestiaire Collective'), 'VC');
      expect(initialesDepuisNom('Vinted'), 'Vi');
      expect(initialesDepuisNom('eBay'), 'Eb');
      expect(initialesDepuisNom('  '), '?');
      expect(initialesDepuisNom('Ma Boutique Fripe'), 'MB');
    });

    test('trouverPlateforme : casse, catalogue et repli générique', () {
      expect(trouverPlateforme(const [], 'vinted').nom, 'Vinted');
      final inconnue = trouverPlateforme(const [], 'Brocante du dimanche');
      expect(inconnue.nom, 'Brocante du dimanche');
      expect(inconnue.initiales, 'BD');
      expect(trouverPlateforme(const [], '').nom, 'Non renseignée');
    });

    test('fusion : les nouveautés du catalogue réapparaissent', () {
      const persistee = [
        PlateformeInfo(
          nom: 'Vinted',
          couleur: 1,
          initiales: 'Vi',
          active: false,
        ),
        PlateformeInfo(
          nom: 'Ma friperie',
          couleur: 2,
          initiales: 'MF',
          personnalisee: true,
        ),
      ];
      final fusion = fusionnerCatalogue(persistee);
      expect(fusion.first.nom, 'Vinted');
      expect(fusion.first.active, isFalse); // choix utilisateur conservé
      expect(fusion.map((p) => p.nom), contains('Ma friperie'));
      expect(fusion.map((p) => p.nom), contains('Depop'));
      expect(fusionnerCatalogue(const []).length, cataloguePlateformes.length);
    });

    test('validation des noms personnalisés', () {
      expect(validerNomPlateforme(cataloguePlateformes, '  '), isNotNull);
      expect(validerNomPlateforme(cataloguePlateformes, 'vinted'), isNotNull);
      expect(validerNomPlateforme(cataloguePlateformes, 'Ma friperie'), isNull);
      expect(
        validerNomPlateforme(
          cataloguePlateformes,
          'Vinted',
          nomActuel: 'Vinted',
        ),
        isNull,
      );
    });

    test('sélecteurs : actives + valeur courante désactivée', () {
      final liste = [
        for (final p in cataloguePlateformes)
          p.nom == 'Vinted' ? p.copyWith(active: false) : p,
      ];
      final proposees = plateformesProposees(liste, valeurCourante: 'Vinted');
      expect(proposees.map((p) => p.nom), contains('Vinted'));
      expect(
        plateformesProposees(liste).map((p) => p.nom),
        isNot(contains('Vinted')),
      );
    });

    test('JSON aller-retour et lecture tolérante', () {
      const p = PlateformeInfo(
        nom: 'Ma friperie',
        couleur: 0xFF123456,
        initiales: 'MF',
        icone: 'favorite',
        personnalisee: true,
        active: false,
      );
      expect(PlateformeInfo.fromJson(p.toJson()), p);
      expect(PlateformeInfo.fromJson(null), isNull);
      expect(PlateformeInfo.fromJson({'nom': ''}), isNull);
      expect(
        PlateformeInfo.fromJson({'nom': 'X', 'icone': 'inconnue'})!.icone,
        'storefront',
      );
    });
  });

  group('notifications locales (étape 13)', () {
    final maintenant = DateTime(2026, 12, 12);

    List<NotificationLocale> generer({
      List<ArticleNotif> articles = const [],
      List<VenteNotif> ventes = const [],
      double objectif = 0,
      double benefice = 0,
      ReglagesNotifications? reglages,
    }) {
      return genererNotifications(
        articles: articles,
        ventes: ventes,
        objectifMensuel: objectif,
        beneficeMois: benefice,
        maintenant: maintenant,
        reglages: reglages ?? reglagesNotificationsDefaut(),
      );
    }

    test('stock dormant : palier 30 jours, capital et plus ancien', () {
      final notifs = generer(articles: [
        ArticleNotif(
          nom: 'Veste en jean',
          dateAchat: DateTime(2026, 9, 1),
          prixAchat: 12,
          vendu: false,
        ),
        ArticleNotif(
          nom: 'Robe',
          dateAchat: DateTime(2026, 12, 1),
          prixAchat: 8,
          vendu: false,
        ),
        ArticleNotif(
          nom: 'Vendu vieux',
          dateAchat: DateTime(2026, 1, 1),
          prixAchat: 5,
          vendu: true,
        ),
      ]);
      final dormants =
          notifs.where((n) => n.type == TypeNotification.stockDormant);
      expect(dormants, hasLength(1));
      expect(dormants.first.corps, contains('Veste en jean'));
      expect(dormants.first.corps, contains('12,00 €'));
      expect(dormants.first.route, '/stock');
    });

    test('objectif proche puis atteint, une seule notification', () {
      final proche = generer(objectif: 100, benefice: 85);
      expect(
        proche.where((n) => n.type == TypeNotification.objectif),
        hasLength(1),
      );
      final atteint = generer(objectif: 100, benefice: 120);
      expect(atteint.first.titre, contains('atteint'));
      expect(generer(objectif: 100, benefice: 50), isEmpty);
      expect(generer(objectif: 0, benefice: 500), isEmpty);
    });

    test('DAC7 : approche à 80 %, dépassement, par plateforme', () {
      final ventes = [
        for (var i = 0; i < 25; i++)
          VenteNotif(
            plateforme: 'Vinted',
            dateVente: DateTime(2026, 6, 1),
            prixReel: 40,
            marge: 10,
          ),
        VenteNotif(
          plateforme: 'eBay',
          dateVente: DateTime(2026, 6, 1),
          prixReel: 50,
          marge: 10,
        ),
        VenteNotif(
          plateforme: 'Vinted',
          dateVente: DateTime(2025, 6, 1), // autre année : ignorée
          prixReel: 999,
          marge: 10,
        ),
      ];
      final dac7 = generer(ventes: ventes)
          .where((n) => n.type == TypeNotification.dac7)
          .toList();
      expect(dac7, hasLength(1));
      expect(dac7.first.titre, contains('Vinted'));
    });

    test('bilan hebdomadaire et déduplication par clé', () {
      final ventes = [
        VenteNotif(
          plateforme: 'Vinted',
          dateVente: DateTime(2026, 12, 10),
          prixReel: 30,
          marge: 15,
        ),
      ];
      final a = generer(ventes: ventes);
      final b = generer(ventes: ventes);
      expect(a.map((n) => n.cle).toSet().length, a.length);
      expect(a.map((n) => n.cle), b.map((n) => n.cle));
      expect(
        a.where((n) => n.type == TypeNotification.bilanHebdo),
        hasLength(1),
      );
    });

    test('réglages par type respectés', () {
      final reglages = reglagesNotificationsDefaut()
        ..[TypeNotification.stockDormant] = false;
      final notifs = generer(
        articles: [
          ArticleNotif(
            nom: 'Vieux',
            dateAchat: DateTime(2026, 1, 1),
            prixAchat: 5,
            vendu: false,
          ),
        ],
        reglages: reglages,
      );
      expect(
        notifs.where((n) => n.type == TypeNotification.stockDormant),
        isEmpty,
      );
    });
  });

  group('publicité maison (étape 13)', () {
    test('gratuit + onglets : affichée ; Premium : jamais', () {
      expect(
        doitAfficherPublicite(
          premium: false,
          fermeePourSession: false,
          ecran: EcranPublicite.onglets,
        ),
        isTrue,
      );
      expect(
        doitAfficherPublicite(
          premium: true,
          fermeePourSession: false,
          ecran: EcranPublicite.onglets,
        ),
        isFalse,
      );
    });

    test('fermée pour la session, absente paywall et brocante', () {
      expect(
        doitAfficherPublicite(
          premium: false,
          fermeePourSession: true,
          ecran: EcranPublicite.onglets,
        ),
        isFalse,
      );
      for (final ecran in [EcranPublicite.paywall, EcranPublicite.brocante]) {
        expect(
          doitAfficherPublicite(
            premium: false,
            fermeePourSession: false,
            ecran: ecran,
          ),
          isFalse,
        );
      }
    });

    test('rotation quotidienne stable des messages', () {
      final a = messagePubliciteDuJour(DateTime(2026, 12, 12, 8));
      final b = messagePubliciteDuJour(DateTime(2026, 12, 12, 22));
      expect(a, b);
      expect(messagesPublicite, contains(a));
    });
  });
}
