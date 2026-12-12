import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/dashboard/domain/insights.dart';

Article article({
  int id = 1,
  String nom = 'Article',
  String categorie = 'Vêtements',
  double prixAchat = 10,
  String statut = 'en_stock',
  DateTime? dateAchat,
}) =>
    Article(
      id: id,
      nom: nom,
      categorie: categorie,
      dateAchat: dateAchat ?? DateTime(2026, 12, 1),
      prixAchat: prixAchat,
      lieuAchat: '',
      statut: statut,
      fraisEnvoiEstime: 0,
      autresFrais: 0,
      plateforme: 'Vinted',
      creeLe: DateTime(2026, 12, 1),
    );

VenteAvecArticle vente({
  required Article a,
  double prixReel = 30,
  double fraisReels = 0,
  DateTime? dateVente,
  String plateforme = 'Vinted',
}) =>
    VenteAvecArticle(
      vente: Vente(
        id: a.id,
        articleId: a.id,
        prixReel: prixReel,
        dateVente: dateVente ?? DateTime(2026, 12, 10),
        fraisReels: fraisReels,
        plateforme: plateforme,
      ),
      article: a,
    );

void main() {
  final maintenant = DateTime(2026, 12, 15);

  group('tendanceMois', () {
    test('hausse vs mois précédent avec pourcentage', () {
      final ventes = [
        vente(a: article(id: 1), prixReel: 40), // marge 30 en décembre
        vente(
          a: article(id: 2),
          prixReel: 30,
          dateVente: DateTime(2026, 11, 10),
        ), // marge 20 en novembre
      ];
      final t = tendanceMois(ventes, maintenant);
      expect(t.beneficeMois, 30);
      expect(t.beneficeMoisPrecedent, 20);
      expect(t.ecartEuros, 10);
      expect(t.ecartPourcent, closeTo(0.5, 0.001));
      expect(t.enHausse, isTrue);
    });

    test('mois précédent à zéro : pourcentage null', () {
      final t = tendanceMois([vente(a: article())], maintenant);
      expect(t.ecartPourcent, isNull);
      expect(t.enHausse, isTrue);
    });

    test('changement d’année : décembre vs novembre, janvier vs décembre',
        () {
      final ventes = [
        vente(a: article(id: 1), dateVente: DateTime(2027, 1, 5)),
        vente(
          a: article(id: 2),
          prixReel: 20,
          dateVente: DateTime(2026, 12, 20),
        ),
      ];
      final t = tendanceMois(ventes, DateTime(2027, 1, 15));
      expect(t.beneficeMois, 20);
      expect(t.beneficeMoisPrecedent, 10);
    });
  });

  group('genererInsights', () {
    test('sans données : aucun insight', () {
      expect(
        genererInsights(
          ventes: const [],
          articles: const [],
          maintenant: maintenant,
        ),
        isEmpty,
      );
    });

    test('meilleure catégorie, plateforme, rotation et dormant', () {
      final a1 = article(id: 1, categorie: 'Chaussures');
      final a2 = article(
        id: 2,
        categorie: 'Vêtements',
        dateAchat: DateTime(2026, 9, 1),
      );
      final insights = genererInsights(
        ventes: [
          vente(a: a1, prixReel: 60),
          vente(a: article(id: 3), prixReel: 25, plateforme: 'eBay'),
        ],
        articles: [a2],
        maintenant: maintenant,
        objectifMensuel: 100,
      );
      final titres = insights.map((i) => i.titre).join(' | ');
      expect(titres, contains('Chaussures'));
      expect(titres, contains('Vinted'));
      expect(titres, contains('Rotation moyenne'));
      expect(titres, contains('dormant'));
      expect(titres, contains('Projection fin de mois'));
    });
  });

  group('scoreSanteStock', () {
    test('sans données : neutre 50 expliqué', () {
      final score = scoreSanteStock(
        ventes: const [],
        articles: const [],
        maintenant: maintenant,
      );
      expect(score.score, 50);
      expect(score.details, isNotEmpty);
    });

    test('stock qui tourne vite, rien de dormant, tout bénéficiaire', () {
      final vendu = article(
        id: 1,
        statut: 'vendu',
        dateAchat: DateTime(2026, 12, 5),
      );
      final score = scoreSanteStock(
        ventes: [vente(a: vendu, dateVente: DateTime(2026, 12, 12))],
        articles: [article(id: 2, dateAchat: DateTime(2026, 12, 10))],
        maintenant: maintenant,
      );
      expect(score.score, greaterThanOrEqualTo(90));
      expect(score.libelle, 'Excellent');
      expect(score.details.length, 3);
    });

    test('stock dormant et ventes à perte : score bas', () {
      final vieux = article(
        id: 1,
        dateAchat: DateTime(2026, 6, 1),
      );
      final score = scoreSanteStock(
        ventes: [
          vente(
            a: article(id: 2, statut: 'vendu', prixAchat: 50, dateAchat: DateTime(2026, 6, 1)),
            prixReel: 20,
            dateVente: DateTime(2026, 12, 10),
          ),
        ],
        articles: [vieux],
        maintenant: maintenant,
      );
      expect(score.score, lessThan(40));
      expect(score.libelle, 'Critique');
    });
  });

  group('rapportMensuelTexte', () {
    test('contient les chiffres du mois et le score', () {
      final rapport = rapportMensuelTexte(
        ventes: [vente(a: article(), prixReel: 45, fraisReels: 5)],
        articles: [article(id: 2)],
        maintenant: maintenant,
        tauxCotisations: 0.123,
        objectifMensuel: 100,
        nomBoutique: 'Fripe de Léa',
      );
      expect(rapport, contains('décembre 2026'));
      expect(rapport, contains('Fripe de Léa'));
      expect(rapport, contains('Ventes : 1'));
      expect(rapport, contains('45,00 €'));
      expect(rapport, contains('Après cotisations estimées'));
      expect(rapport, contains('Score de santé du stock'));
      expect(rapport, contains('Vêtements'));
    });
  });
}
