import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/features/abonnement/application/service_abonnement_indisponible.dart';
import 'package:stockfripe/features/abonnement/domain/abonnement_produits.dart';

void main() {
  group('essai gratuit', () {
    test('conversion en jours selon l’unité', () {
      expect(joursEssai(7, UnitePeriode.jour), 7);
      expect(joursEssai(1, UnitePeriode.semaine), 7);
      expect(joursEssai(2, UnitePeriode.semaine), 14);
      expect(joursEssai(1, UnitePeriode.mois), 30);
      expect(joursEssai(1, UnitePeriode.an), 365);
    });

    test('nombre nul ou négatif : pas d’essai', () {
      expect(joursEssai(0, UnitePeriode.jour), 0);
      expect(joursEssai(-3, UnitePeriode.mois), 0);
    });
  });

  group('libellés des produits', () {
    test('période affichée sur le paywall', () {
      expect(libellePeriode(TypeForfait.mensuel), 'mois');
      expect(libellePeriode(TypeForfait.annuel), 'an');
      expect(libellePeriode(TypeForfait.hebdomadaire), 'semaine');
    });

    test('titres fixes pour les forfaits connus', () {
      expect(
        titreProduit(TypeForfait.mensuel, 'Premium (StockFripe)'),
        'Premium mensuel',
      );
      expect(
        titreProduit(TypeForfait.annuel, 'Premium (StockFripe)'),
        'Premium annuel',
      );
    });

    test('autre forfait : titre du store sans le nom de l’app', () {
      expect(
        titreProduit(TypeForfait.autre, 'Premium à vie (StockFripe)'),
        'Premium à vie',
      );
      expect(titreProduit(TypeForfait.autre, ''), 'Premium');
      expect(titreProduit(TypeForfait.autre, '(StockFripe)'), 'Premium');
    });
  });

  group('rapprochement des identifiants Android', () {
    const ids = ['premium_mensuel:mensuel', 'premium_annuel:annuel'];

    test('le droit « premium_annuel » retrouve le produit avec offre', () {
      expect(
        rapprocherIdProduit('premium_annuel', ids),
        'premium_annuel:annuel',
      );
    });

    test('identifiant déjà complet : rendu tel quel', () {
      expect(
        rapprocherIdProduit('premium_mensuel:mensuel', ids),
        'premium_mensuel:mensuel',
      );
    });

    test('aucune correspondance : l’identifiant du droit est conservé', () {
      expect(rapprocherIdProduit('inconnu', ids), 'inconnu');
      expect(rapprocherIdProduit('premium_annuel', const []), 'premium_annuel');
    });

    test('ne confond pas deux identifiants qui se ressemblent', () {
      expect(
        rapprocherIdProduit('premium', ['premium_annuel:annuel']),
        'premium',
      );
    });
  });

  group('service indisponible (garde-fou des versions publiées)', () {
    const service = ServiceAbonnementIndisponible();

    test('aucun produit, jamais Premium', () async {
      expect(await service.produits(), isEmpty);
      expect(await service.estPremium(), isFalse);
      expect(await service.observerPremium().first, isFalse);
      expect(await service.details(), isNull);
    });

    test(
      'l’achat est refusé au lieu d’accorder Premium gratuitement',
      () async {
        await expectLater(
          service.acheter('premium_annuel'),
          throwsA(isA<StateError>()),
        );
        expect(await service.estPremium(), isFalse);
      },
    );

    test('la restauration ne fait rien et ne plante pas', () async {
      await service.restaurer();
      expect(await service.estPremium(), isFalse);
    });
  });
}
