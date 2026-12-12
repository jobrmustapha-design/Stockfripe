import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/stock/domain/lots.dart';

Article article({
  required int id,
  required String lieuAchat,
  double prixAchat = 10,
  double? prixVenteVise,
  String statut = 'en_stock',
}) {
  return Article(
    id: id,
    nom: 'Article $id',
    categorie: 'Divers',
    dateAchat: DateTime(2026, 1, 1),
    prixAchat: prixAchat,
    lieuAchat: lieuAchat,
    statut: statut,
    prixVenteVise: prixVenteVise,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: '',
    creeLe: DateTime(2026),
  );
}

void main() {
  group('repartirPrixLot égalitaire', () {
    test('parts égales, somme exacte', () {
      final parts = repartirPrixLot(
        prixTotal: 30,
        prixVenteVises: [null, null, null],
        mode: ModeRepartitionLot.egalitaire,
      );
      expect(parts, [10, 10, 10]);
    });

    test('arrondi au centime, somme exacte (10 € / 3)', () {
      final parts = repartirPrixLot(
        prixTotal: 10,
        prixVenteVises: [null, null, null],
        mode: ModeRepartitionLot.egalitaire,
      );
      expect(parts.fold<double>(0, (s, p) => s + p), closeTo(10, 0.001));
      expect(parts, contains(3.34));
    });

    test('lot vide ou prix nul', () {
      expect(
        repartirPrixLot(
          prixTotal: 50,
          prixVenteVises: const [],
          mode: ModeRepartitionLot.egalitaire,
        ),
        isEmpty,
      );
      expect(
        repartirPrixLot(
          prixTotal: 0,
          prixVenteVises: [10, 20],
          mode: ModeRepartitionLot.proportionnel,
        ),
        [0, 0],
      );
    });
  });

  group('repartirPrixLot proportionnel', () {
    test('proportionnel aux prix visés', () {
      final parts = repartirPrixLot(
        prixTotal: 40,
        prixVenteVises: [30, 10],
        mode: ModeRepartitionLot.proportionnel,
      );
      expect(parts, [30, 10]);
    });

    test('repli égalitaire sans prix visé', () {
      final parts = repartirPrixLot(
        prixTotal: 20,
        prixVenteVises: [null, 0],
        mode: ModeRepartitionLot.proportionnel,
      );
      expect(parts, [10, 10]);
    });

    test('somme exacte avec centimes', () {
      final parts = repartirPrixLot(
        prixTotal: 99.99,
        prixVenteVises: [15, 25, 7.5, null],
        mode: ModeRepartitionLot.proportionnel,
      );
      expect(parts.fold<double>(0, (s, p) => s + p), closeTo(99.99, 0.001));
      expect(parts.last, lessThan(parts.first));
    });
  });

  group('convention lieuAchat du lot', () {
    test('aller-retour nom du lot, avec et sans lieu', () {
      expect(nomLotDepuisLieu(lieuAchatLot('Sac Zara')), 'Sac Zara');
      expect(
        nomLotDepuisLieu(lieuAchatLot('Sac Zara', lieu: 'Vide-grenier')),
        'Sac Zara',
      );
      expect(nomLotDepuisLieu('Vide-grenier'), isNull);
      expect(nomLotDepuisLieu(''), isNull);
    });
  });

  group('resumerLots', () {
    test('coût, ventes, bénéfice et potentiel par lot', () {
      final articles = [
        article(
          id: 1,
          lieuAchat: lieuAchatLot('Sac Zara'),
          prixAchat: 5,
          prixVenteVise: 20,
          statut: 'vendu',
        ),
        article(
          id: 2,
          lieuAchat: lieuAchatLot('Sac Zara', lieu: 'Brocante'),
          prixAchat: 5,
          prixVenteVise: 15,
        ),
        article(id: 3, lieuAchat: 'Boutique', prixAchat: 8),
      ];
      final ventes = [
        VenteAvecArticle(
          vente: Vente(
            id: 1,
            articleId: 1,
            prixReel: 18,
            dateVente: DateTime(2026, 2, 1),
            fraisReels: 2,
            plateforme: 'Vinted',
          ),
          article: articles[0],
        ),
      ];
      final lots = resumerLots(articles, ventes);
      expect(lots, hasLength(1));
      final lot = lots.single;
      expect(lot.nom, 'Sac Zara');
      expect(lot.nombreArticles, 2);
      expect(lot.nombreVendus, 1);
      expect(lot.nombreRestants, 1);
      expect(lot.coutTotal, 10);
      expect(lot.chiffreAffairesRealise, 18);
      expect(lot.beneficeRealise, 11);
      expect(lot.margePotentielleRestante, 10);
      expect(lot.rentabilise, isTrue);
    });

    test('aucun lot = liste vide', () {
      expect(resumerLots(const [], const []), isEmpty);
    });
  });
}
