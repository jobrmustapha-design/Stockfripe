import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/dashboard/domain/bilan_pro.dart';

VenteAvecArticle vente({
  required int id,
  required double prixReel,
  double prixAchat = 10,
  double fraisReels = 0,
  String plateforme = 'Vinted',
  DateTime? dateVente,
}) {
  final date = dateVente ?? DateTime(2026, 6, 1);
  return VenteAvecArticle(
    vente: Vente(
      id: id,
      articleId: id,
      prixReel: prixReel,
      dateVente: date,
      fraisReels: fraisReels,
      plateforme: plateforme,
    ),
    article: Article(
      id: id,
      nom: 'Article $id',
      categorie: 'Divers',
      dateAchat: DateTime(2026, 1, 1),
      prixAchat: prixAchat,
      lieuAchat: '',
      statut: 'vendu',
      fraisEnvoiEstime: 0,
      autresFrais: 0,
      plateforme: plateforme,
      creeLe: DateTime(2026),
    ),
  );
}

Article article({
  required int id,
  required DateTime dateAchat,
  double prixAchat = 10,
  double? prixVenteVise,
  String statut = 'en_vente',
}) {
  return Article(
    id: id,
    nom: 'Article $id',
    categorie: 'Divers',
    dateAchat: dateAchat,
    prixAchat: prixAchat,
    lieuAchat: '',
    statut: statut,
    prixVenteVise: prixVenteVise,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: 'Vinted',
    creeLe: DateTime(2026),
  );
}

void main() {
  final maintenant = DateTime(2026, 12, 12);

  group('compteurs DAC7', () {
    test('par plateforme, année en cours uniquement', () {
      final compteurs = compteursDac7(
        [
          vente(id: 1, prixReel: 100),
          vente(id: 2, prixReel: 50),
          vente(id: 3, prixReel: 30, plateforme: 'eBay'),
          vente(id: 4, prixReel: 999, dateVente: DateTime(2025, 6, 1)),
        ],
        maintenant,
      );
      expect(compteurs.length, 2);
      final vinted = compteurs.firstWhere((c) => c.plateforme == 'Vinted');
      expect(vinted.nombreVentes, 2);
      expect(vinted.chiffreAffaires, 150);
      expect(vinted.seuilsDepasses, isFalse);
      expect(vinted.approche, isFalse);
    });

    test('approche et dépassement des seuils', () {
      final ventes = [
        for (var i = 0; i < 31; i++) vente(id: i, prixReel: 100),
      ];
      final compteur = compteursDac7(ventes, maintenant).single;
      expect(compteur.nombreVentes, 31);
      expect(compteur.chiffreAffaires, 3100);
      expect(compteur.seuilsDepasses, isTrue);

      final proche = compteursDac7(
        [for (var i = 0; i < 24; i++) vente(id: i, prixReel: 10)],
        maintenant,
      ).single;
      expect(proche.approche, isTrue);
      expect(proche.seuilsDepasses, isFalse);
    });
  });

  group('bénéfice après cotisations et par plateforme', () {
    test('déduit les cotisations du CA de l’année', () {
      final benefice = beneficeApresCotisations(
        [vente(id: 1, prixReel: 100, prixAchat: 40)],
        maintenant,
        0.123,
      );
      // Marge 60 - 12,3 = 47,7
      expect(benefice, closeTo(47.7, 0.001));
    });

    test('répartition par plateforme triée par bénéfice', () {
      final lignes = bilanParPlateforme(
        [
          vente(id: 1, prixReel: 100, prixAchat: 40),
          vente(id: 2, prixReel: 50, prixAchat: 10, plateforme: 'eBay'),
        ],
        maintenant,
      );
      expect(lignes.first.plateforme, 'Vinted');
      expect(lignes.first.benefice, closeTo(60, 0.001));
      expect(lignes.last.chiffreAffaires, 50);
    });
  });

  group('objectif mensuel', () {
    test('progression, reste et projection', () {
      final p = progressionObjectif(
        objectif: 300,
        beneficeMois: 120,
        maintenant: DateTime(2026, 12, 12),
      );
      expect(p.progression, closeTo(0.4, 0.001));
      expect(p.reste, closeTo(180, 0.001));
      expect(p.projectionFinDeMois, closeTo(120 / 12 * 31, 0.001));
      expect(p.atteint, isFalse);
    });

    test('objectif atteint et objectif nul', () {
      expect(
        progressionObjectif(
          objectif: 100,
          beneficeMois: 150,
          maintenant: maintenant,
        ).atteint,
        isTrue,
      );
      expect(
        progressionObjectif(
          objectif: 0,
          beneficeMois: 50,
          maintenant: maintenant,
        ).progression,
        0,
      );
    });
  });

  group('stock dormant', () {
    test('paliers 30/60/90 et capital immobilisé', () {
      final resume = stockDormant(
        [
          article(id: 1, dateAchat: DateTime(2026, 12, 1), prixAchat: 5),
          article(id: 2, dateAchat: DateTime(2026, 11, 1), prixAchat: 10),
          article(id: 3, dateAchat: DateTime(2026, 8, 1), prixAchat: 20),
          article(
            id: 4,
            dateAchat: DateTime(2026, 1, 1),
            prixAchat: 99,
            statut: 'vendu',
          ),
        ],
        maintenant,
      );
      expect(resume.articles.length, 2);
      expect(resume.capitalImmobilise, 30);
      expect(resume.articles.first.article.id, 3);
      expect(resume.articles.first.palierJours, 90);
      expect(resume.articles.last.palierJours, 30);
    });

    test('baisse suggérée bornée par le prix plancher', () {
      expect(
        prixSuggereDormant(prixVenteVise: 100, palierJours: 30),
        closeTo(90, 0.001),
      );
      expect(
        prixSuggereDormant(
          prixVenteVise: 100,
          palierJours: 90,
          prixPlancherArticle: 85,
        ),
        closeTo(85, 0.001),
      );
      expect(
        prixSuggereDormant(
          prixVenteVise: 100,
          palierJours: 90,
          prixPlancherArticle: 120,
        ),
        isNull,
      );
      expect(prixSuggereDormant(prixVenteVise: null, palierJours: 90), isNull);
    });
  });
}
