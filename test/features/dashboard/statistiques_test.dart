import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/dashboard/domain/statistiques.dart';

VenteAvecArticle vente({
  required int id,
  required double prixReel,
  required double fraisReels,
  required double prixAchat,
  required DateTime dateVente,
  DateTime? dateAchat,
  String categorie = 'Divers',
}) {
  return VenteAvecArticle(
    vente: Vente(
      id: id,
      articleId: id,
      prixReel: prixReel,
      dateVente: dateVente,
      fraisReels: fraisReels,
      plateforme: 'Vinted',
    ),
    article: Article(
      id: id,
      nom: 'Article $id',
      categorie: categorie,
      dateAchat: dateAchat ?? dateVente.subtract(const Duration(days: 10)),
      prixAchat: prixAchat,
      lieuAchat: '',
      statut: 'vendu',
      fraisEnvoiEstime: 0,
      autresFrais: 0,
      plateforme: 'Vinted',
      creeLe: DateTime(2026),
    ),
  );
}

Article articleEnStock({required int id, required double prixAchat}) {
  return Article(
    id: id,
    nom: 'Stock $id',
    categorie: 'Divers',
    dateAchat: DateTime(2026, 12, 1),
    prixAchat: prixAchat,
    lieuAchat: '',
    statut: 'en_stock',
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: '',
    creeLe: DateTime(2026),
  );
}

void main() {
  final maintenant = DateTime(2026, 12, 12, 10);

  group('calculerStatistiques', () {
    test('sans aucune vente', () {
      final s = calculerStatistiques(
        [],
        [articleEnStock(id: 1, prixAchat: 30)],
        maintenant,
      );
      expect(s.beneficeMois, 0);
      expect(s.beneficeAnnee, 0);
      expect(s.nombreVendus, 0);
      expect(s.delaiMoyenJours, isNull);
      expect(s.valeurStock, 30);
      expect(s.beneficesParCategorie, isEmpty);
      expect(s.beneficesParMois.length, 6);
    });

    test('bénéfices du mois, de l’année, CA et délai moyen', () {
      final ventes = [
        // Ce mois-ci : 40 − 20 − 5 = 15 € de marge.
        vente(
          id: 1,
          prixReel: 40,
          fraisReels: 5,
          prixAchat: 20,
          dateVente: DateTime(2026, 12, 5),
          dateAchat: DateTime(2026, 11, 25),
          categorie: 'Vêtements',
        ),
        // Le mois dernier : 30 − 10 − 0 = 20 € de marge.
        vente(
          id: 2,
          prixReel: 30,
          fraisReels: 0,
          prixAchat: 10,
          dateVente: DateTime(2026, 11, 15),
          dateAchat: DateTime(2026, 11, 1),
          categorie: 'Électronique',
        ),
        // L'an dernier : ne compte pas dans l'année ni le mois.
        vente(
          id: 3,
          prixReel: 50,
          fraisReels: 0,
          prixAchat: 20,
          dateVente: DateTime(2025, 6, 1),
          categorie: 'Vêtements',
        ),
      ];
      final s = calculerStatistiques(ventes, [], maintenant);
      expect(s.beneficeMois, closeTo(15, 0.001));
      expect(s.beneficeAnnee, closeTo(35, 0.001));
      expect(s.chiffreAffairesAnnee, closeTo(70, 0.001));
      expect(s.nombreVendus, 3);
      // Délais : 10 j et 14 j et ~10 j → moyenne selon défaut de 10 j.
      expect(s.delaiMoyenJours, isNotNull);
      // Catégories : Vêtements 15 + 30 = 45 €, Électronique 20 €.
      expect(s.beneficesParCategorie.first.key, 'Vêtements');
      expect(s.beneficesParCategorie.first.value, closeTo(45, 0.001));
      // Graphique : décembre = 15 €, novembre = 20 €.
      expect(s.beneficesParMois.last.mois, 12);
      expect(s.beneficesParMois.last.montant, closeTo(15, 0.001));
      expect(
        s.beneficesParMois.firstWhere((b) => b.mois == 11).montant,
        closeTo(20, 0.001),
      );
    });

    test('la valeur du stock exclut les articles vendus', () {
      final s = calculerStatistiques(
        [],
        [
          articleEnStock(id: 1, prixAchat: 12),
          articleEnStock(id: 2, prixAchat: 8),
          vente(
            id: 3,
            prixReel: 20,
            fraisReels: 0,
            prixAchat: 5,
            dateVente: maintenant,
          ).article,
        ],
        maintenant,
      );
      expect(s.valeurStock, closeTo(20, 0.001));
    });
  });
}
