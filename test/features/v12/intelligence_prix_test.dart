import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/calcul/domain/estimation_prix.dart';
import 'package:stockfripe/features/dashboard/domain/comparateur_periodes.dart';
import 'package:stockfripe/features/dashboard/domain/objectif_annuel.dart';
import 'package:stockfripe/features/stock/domain/code_inventaire.dart';

Article _article({
  required int id,
  String nom = 'Veste en jean',
  String categorie = 'Vêtements',
  double prixAchat = 10,
  DateTime? dateAchat,
  double? prixVenteVise = 25,
}) => Article(
  id: id,
  nom: nom,
  categorie: categorie,
  dateAchat: dateAchat ?? DateTime(2026, 11, 1),
  prixAchat: prixAchat,
  lieuAchat: 'Brocante',
  statut: 'vendu',
  prixVenteVise: prixVenteVise,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: 'Vinted',
  creeLe: DateTime(2026, 11, 1),
);

VenteAvecArticle _vente({
  required int id,
  String nom = 'Veste en jean',
  String categorie = 'Vêtements',
  double prixReel = 30,
  double prixAchat = 10,
  double fraisReels = 0,
  DateTime? dateVente,
  DateTime? dateAchat,
}) => VenteAvecArticle(
  vente: Vente(
    id: id,
    articleId: id,
    prixReel: prixReel,
    dateVente: dateVente ?? DateTime(2026, 12, 10),
    fraisReels: fraisReels,
    plateforme: 'Vinted',
  ),
  article: _article(
    id: id,
    nom: nom,
    categorie: categorie,
    prixAchat: prixAchat,
    dateAchat: dateAchat,
  ),
);

Depense _depense({required int id, double montant = 5, DateTime? date}) =>
    Depense(
      id: id,
      libelle: 'Emballage',
      montant: montant,
      date: date ?? DateTime(2026, 12, 5),
      categorie: 'emballage',
      note: '',
      creeLe: DateTime(2026, 12, 5),
    );

void main() {
  group('estimation par historique (étape 22)', () {
    test('nom proche : médiane, fourchette min-max, délai moyen', () {
      final estimation = estimerPrixParHistorique(
        nom: 'Veste en jean slim',
        categorie: 'Vêtements',
        ventes: [
          _vente(id: 1, prixReel: 20, dateAchat: DateTime(2026, 11, 20)),
          _vente(id: 2, nom: 'Veste jean', prixReel: 30),
          _vente(
            id: 3,
            nom: 'Chaussures cuir',
            categorie: 'Chaussures',
            prixReel: 99,
          ),
        ],
      );
      expect(estimation.suffisante, isTrue);
      expect(estimation.base, BaseEstimation.nomProche);
      expect(estimation.nombreComparables, 2);
      expect(estimation.prixMedian, 25);
      expect(estimation.prixSuggere, 25);
      expect(estimation.fourchetteBas, 20);
      expect(estimation.fourchetteHaut, 30);
      // Délais : 20 j (20 nov → 10 déc) et 39 j (1er nov → 10 déc).
      expect(estimation.delaiMoyenJours, closeTo(29.5, 0.001));
    });

    test('repli même catégorie si noms trop différents', () {
      final estimation = estimerPrixParHistorique(
        nom: 'Manteau long',
        categorie: 'Vêtements',
        ventes: [
          _vente(id: 1, nom: 'Pantalon toile', prixReel: 12),
          _vente(id: 2, nom: 'Robe été', prixReel: 18),
          _vente(id: 3, nom: 'Pull laine', prixReel: 24),
        ],
      );
      expect(estimation.base, BaseEstimation.memeCategorie);
      expect(estimation.nombreComparables, 3);
      expect(estimation.prixSuggere, 18);
    });

    test('quartiles dès 4 ventes comparables', () {
      final estimation = estimerPrixParHistorique(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        ventes: [
          _vente(id: 1, prixReel: 10),
          _vente(id: 2, prixReel: 20),
          _vente(id: 3, prixReel: 30),
          _vente(id: 4, prixReel: 100),
        ],
      );
      expect(estimation.prixMedian, 25);
      expect(estimation.fourchetteBas, closeTo(17.5, 0.001));
      expect(estimation.fourchetteHaut, closeTo(47.5, 0.001));
    });

    test('historique insuffisant : aucun prix inventé', () {
      final une = estimerPrixParHistorique(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        ventes: [_vente(id: 1)],
      );
      expect(une.suffisante, isFalse);
      expect(une.prixSuggere, isNull);
      expect(une.nombreComparables, 1);

      final aucune = estimerPrixParHistorique(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        ventes: const [],
      );
      expect(aucune.suffisante, isFalse);
      expect(aucune.nombreComparables, 0);
    });

    test('catégorie Divers trop large : pas de repli catégorie', () {
      final estimation = estimerPrixParHistorique(
        nom: 'Objet mystère',
        categorie: 'Divers',
        ventes: [
          _vente(id: 1, nom: 'Lampe bureau', categorie: 'Divers'),
          _vente(id: 2, nom: 'Cadre photo', categorie: 'Divers'),
        ],
      );
      expect(estimation.suffisante, isFalse);
    });

    test('article exclu et prix ≤ 0 ignorés', () {
      final estimation = estimerPrixParHistorique(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        exclureArticleId: 1,
        ventes: [
          _vente(id: 1, prixReel: 50),
          _vente(id: 2, prixReel: 0),
          _vente(id: 3, prixReel: 20),
        ],
      );
      expect(estimation.suffisante, isFalse);
      expect(estimation.nombreComparables, 1);
    });
  });

  group('comparateur de périodes (étape 22)', () {
    final maintenant = DateTime(2026, 12, 12);

    test('mois courant vs précédent, deltas € et %', () {
      final comparaisons = calculerComparaisonsPeriodes(
        maintenant: maintenant,
        ventes: [
          // Décembre : CA 100, bénéfice 60.
          _vente(
            id: 1,
            prixReel: 60,
            prixAchat: 20,
            dateVente: DateTime(2026, 12, 3),
          ),
          _vente(
            id: 2,
            prixReel: 40,
            prixAchat: 20,
            dateVente: DateTime(2026, 12, 9),
          ),
          // Novembre : CA 50, bénéfice 25.
          _vente(
            id: 3,
            prixReel: 50,
            prixAchat: 25,
            dateVente: DateTime(2026, 11, 15),
          ),
        ],
        depenses: [
          _depense(id: 1, montant: 10, date: DateTime(2026, 12, 5)),
          _depense(id: 2, montant: 5, date: DateTime(2026, 11, 5)),
        ],
      );
      final mois = comparaisons.mois;
      expect(mois.courante.chiffreAffaires, 100);
      expect(mois.courante.benefice, 60);
      expect(mois.courante.beneficeNetReel, 50);
      expect(mois.courante.nombreVentes, 2);
      expect(mois.courante.panierMoyen, 50);
      expect(mois.ecartChiffreAffaires.ecart, 50);
      expect(mois.ecartChiffreAffaires.pourcentage, closeTo(100, 0.001));
      expect(mois.ecartNetReel.ecart, 30); // 50 vs 20
      expect(mois.ecartVentes.ecart, 1);
      expect(mois.ecartPanierMoyen.ecart, 0);
      expect(mois.ecartPanierMoyen.pourcentage, 0);
    });

    test('année courante vs précédente, janvier regarde décembre', () {
      final comparaisons = calculerComparaisonsPeriodes(
        maintenant: DateTime(2026, 1, 15),
        ventes: [
          _vente(
            id: 1,
            prixReel: 30,
            prixAchat: 10,
            dateVente: DateTime(2026, 1, 5),
          ),
          _vente(
            id: 2,
            prixReel: 80,
            prixAchat: 30,
            dateVente: DateTime(2025, 12, 20),
          ),
          _vente(
            id: 3,
            prixReel: 20,
            prixAchat: 10,
            dateVente: DateTime(2025, 6, 1),
          ),
        ],
        depenses: const [],
      );
      // Mois précédent de janvier 2026 = décembre 2025.
      expect(comparaisons.mois.precedente.chiffreAffaires, 80);
      expect(comparaisons.mois.courante.chiffreAffaires, 30);
      // Année 2026 vs 2025 complète.
      expect(comparaisons.annee.courante.chiffreAffaires, 30);
      expect(comparaisons.annee.precedente.chiffreAffaires, 100);
      expect(
        comparaisons.annee.ecartChiffreAffaires.pourcentage,
        closeTo(-70, 0.001),
      );
    });

    test('division par zéro honnête : pourcentage null ou 0', () {
      final comparaisons = calculerComparaisonsPeriodes(
        maintenant: maintenant,
        ventes: [
          _vente(
            id: 1,
            prixReel: 30,
            prixAchat: 10,
            dateVente: DateTime(2026, 12, 3),
          ),
        ],
        depenses: const [],
      );
      // Mois précédent vide, mois courant non vide : % non calculable.
      expect(comparaisons.mois.ecartChiffreAffaires.pourcentage, isNull);
      expect(comparaisons.mois.ecartChiffreAffaires.positif, isTrue);
      // Année précédente vide aussi.
      expect(comparaisons.annee.ecartBenefice.pourcentage, isNull);

      final vide = calculerComparaisonsPeriodes(
        maintenant: maintenant,
        ventes: const [],
        depenses: const [],
      );
      expect(vide.mois.ecartChiffreAffaires.ecart, 0);
      expect(vide.mois.ecartChiffreAffaires.pourcentage, 0);
      expect(vide.mois.courante.panierMoyen, 0);
    });
  });

  group('objectif annuel (étape 22)', () {
    test('progression, reste et rythme mensuel', () {
      final progression = progressionObjectifAnnuel(
        objectif: 1200,
        maintenant: DateTime(2026, 10, 15),
        ventes: [
          _vente(
            id: 1,
            prixReel: 500,
            prixAchat: 200,
            dateVente: DateTime(2026, 5, 1),
          ),
          _vente(
            id: 2,
            prixReel: 300,
            prixAchat: 100,
            dateVente: DateTime(2026, 9, 1),
          ),
          // Année précédente : ignorée.
          _vente(
            id: 3,
            prixReel: 999,
            prixAchat: 1,
            dateVente: DateTime(2025, 5, 1),
          ),
        ],
        depenses: [_depense(id: 1, montant: 100, date: DateTime(2026, 6, 1))],
      );
      expect(progression.realiseNetReel, 400); // 300 + 200 − 100
      expect(progression.fraction, closeTo(1 / 3, 0.001));
      expect(progression.pourcentage, closeTo(33.33, 0.01));
      expect(progression.resteAFaire, 800);
      expect(progression.moisRestants, 3); // octobre inclus
      expect(progression.rythmeMensuelNecessaire, closeTo(266.67, 0.01));
      expect(progression.atteint, isFalse);
    });

    test('objectif atteint et décembre : rythme nul', () {
      final progression = progressionObjectifAnnuel(
        objectif: 100,
        maintenant: DateTime(2026, 12, 31),
        ventes: [
          _vente(
            id: 1,
            prixReel: 200,
            prixAchat: 50,
            dateVente: DateTime(2026, 3, 1),
          ),
        ],
        depenses: const [],
      );
      expect(progression.atteint, isTrue);
      expect(progression.fraction, 1);
      expect(progression.pourcentage, 150);
      expect(progression.resteAFaire, 0);
      expect(progression.rythmeMensuelNecessaire, 0);
      expect(progression.moisRestants, 1);
    });

    test('désactivé (0 ou négatif) et réalisé négatif borné', () {
      final desactive = progressionObjectifAnnuel(
        objectif: 0,
        maintenant: DateTime(2026, 6, 1),
        ventes: const [],
        depenses: const [],
      );
      expect(desactive.actif, isFalse);
      expect(desactive.fraction, 0);
      expect(desactive.resteAFaire, 0);

      final negatif = progressionObjectifAnnuel(
        objectif: 500,
        maintenant: DateTime(2026, 6, 1),
        ventes: const [],
        depenses: [_depense(id: 1, montant: 80, date: DateTime(2026, 2, 1))],
      );
      expect(negatif.realiseNetReel, -80);
      expect(negatif.fraction, 0);
      expect(negatif.resteAFaire, 580);
    });
  });

  group('étiquettes QR (étape 22)', () {
    test('texte QR : code, nom, prix visé, aucun lien', () {
      final texte = texteQrEtiquette(_article(id: 7, nom: 'Veste en jean'));
      expect(texte, 'SF-0007\nVeste en jean\nPrix visé : 25,00 €');
      expect(texte.contains('http'), isFalse);
    });

    test('sans prix visé : prix d’achat mentionné comme tel', () {
      final texte = texteQrEtiquette(
        _article(id: 12, prixAchat: 8.5, prixVenteVise: null),
      );
      expect(texte, contains('SF-0012'));
      expect(texte, contains('Prix d’achat : 8,50 €'));
    });
  });
}
