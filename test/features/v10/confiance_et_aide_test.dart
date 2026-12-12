import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/aide/domain/contenu_aide.dart';
import 'package:stockfripe/features/dashboard/domain/bilan_annuel.dart';
import 'package:stockfripe/features/reglages/domain/taille_texte.dart';

Article _article({
  required int id,
  double prixAchat = 10,
  String categorie = 'Vêtements',
  String lieuAchat = 'Brocante de Lille',
}) => Article(
  id: id,
  nom: 'Article $id',
  categorie: categorie,
  dateAchat: DateTime(2026, 1, 10),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: 'vendu',
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: '',
  creeLe: DateTime(2026, 1, 10),
);

VenteAvecArticle _vente({
  required int id,
  required double prixReel,
  required DateTime date,
  double prixAchat = 10,
  double fraisReels = 0,
  String categorie = 'Vêtements',
  String plateforme = 'Vinted',
  String lieuAchat = 'Brocante de Lille',
}) => VenteAvecArticle(
  vente: Vente(
    id: id,
    articleId: id,
    prixReel: prixReel,
    dateVente: date,
    fraisReels: fraisReels,
    plateforme: plateforme,
  ),
  article: _article(
    id: id,
    prixAchat: prixAchat,
    categorie: categorie,
    lieuAchat: lieuAchat,
  ),
);

Depense _depense({required double montant, required DateTime date}) => Depense(
  id: 1,
  libelle: 'Cartons',
  montant: montant,
  date: date,
  categorie: 'emballage',
  note: '',
  creeLe: date,
);

void main() {
  group('pages légales intégrées (étape 20)', () {
    test('CGU : sections clés et mentions honnêtes', () {
      final texte = pageCgu.sections
          .expand((s) => [s.titre, ...s.paragraphes])
          .join('\n');
      expect(pageCgu.titre, contains('Conditions'));
      expect(texte, contains('indépendante'));
      expect(texte, contains('affiliée'));
      expect(texte, contains('indicatifs'));
      expect(texte, contains('Premium'));
      expect(texte, contains(adresseSupport));
      expect(pageCgu.sections.length, greaterThanOrEqualTo(6));
    });

    test('confidentialité : local, aucune collecte, contact', () {
      final texte = pageConfidentialite.sections
          .expand((s) => [s.titre, ...s.paragraphes])
          .join('\n');
      expect(texte, contains('Aucune collecte'));
      expect(texte, contains('sur votre appareil'));
      expect(texte, contains(adresseSupport));
      expect(dateMajLegale, isNotEmpty);
    });

    test('aucun tarif présenté comme officiel', () {
      for (final page in [pageCgu, pageConfidentialite]) {
        final texte = page.sections
            .expand((s) => s.paragraphes)
            .join(' ')
            .toLowerCase();
        expect(texte, isNot(contains('tarif officiel')));
        expect(texte, isNot(contains('prix officiel')));
      }
    });
  });

  group('FAQ aide (étape 20)', () {
    test('requête vide = toute la FAQ', () {
      expect(filtrerFaq(faqStockFripe, ''), hasLength(faqStockFripe.length));
      expect(filtrerFaq(faqStockFripe, '   '), hasLength(faqStockFripe.length));
    });

    test('recherche insensible aux accents et à la casse', () {
      final resultats = filtrerFaq(faqStockFripe, 'SAUVEGARDE');
      expect(resultats, isNotEmpty);
      expect(
        resultats.every(
          (q) =>
              normaliserRecherche('${q.question} ${q.reponse}')
                  .contains('sauvegarde'),
        ),
        isTrue,
      );
      expect(filtrerFaq(faqStockFripe, 'donnees'), isNotEmpty);
    });

    test('tous les mots doivent correspondre', () {
      expect(filtrerFaq(faqStockFripe, 'marge nette'), isNotEmpty);
      expect(filtrerFaq(faqStockFripe, 'marge introuvablexyz'), isEmpty);
    });

    test('lien support mailto pré-rempli avec version', () {
      final lien = lienSupport(versionApplication: '2.2.0');
      expect(lien.scheme, 'mailto');
      expect(lien.path, adresseSupport);
      expect(lien.queryParameters['subject'], contains('2.2.0'));
      expect(lien.queryParameters['body'], contains('StockFripe 2.2.0'));
    });
  });

  group('taille du texte (étape 20)', () {
    test('facteurs croissants et défaut standard', () {
      expect(TailleTexte.compacte.facteur, lessThan(1));
      expect(TailleTexte.standard.facteur, 1);
      expect(
        TailleTexte.grande.facteur,
        greaterThan(TailleTexte.standard.facteur),
      );
      expect(
        TailleTexte.tresGrande.facteur,
        greaterThan(TailleTexte.grande.facteur),
      );
      expect(TailleTexte.depuisNom(null), TailleTexte.standard);
      expect(TailleTexte.depuisNom('inconnu'), TailleTexte.standard);
      expect(TailleTexte.depuisNom('grande'), TailleTexte.grande);
    });

    test('facteur borné système × réglage', () {
      expect(
        facteurTexteBorne(facteurSysteme: 1, taille: TailleTexte.standard),
        1,
      );
      expect(
        facteurTexteBorne(facteurSysteme: 2, taille: TailleTexte.tresGrande),
        facteurTexteMax,
      );
      expect(
        facteurTexteBorne(facteurSysteme: 0.5, taille: TailleTexte.compacte),
        facteurTexteMin,
      );
      expect(
        facteurTexteBorne(facteurSysteme: 1, taille: TailleTexte.grande),
        closeTo(1.15, 0.001),
      );
    });
  });

  group('bilan annuel (étape 20)', () {
    final ventes = [
      _vente(id: 1, prixReel: 30, date: DateTime(2026, 3, 5)),
      _vente(
        id: 2,
        prixReel: 50,
        date: DateTime(2026, 3, 20),
        fraisReels: 5,
        categorie: 'Chaussures',
        plateforme: 'Leboncoin',
        lieuAchat: 'Vide-grenier Arras',
      ),
      _vente(id: 3, prixReel: 20, date: DateTime(2026, 7, 2)),
      _vente(id: 4, prixReel: 99, date: DateTime(2025, 12, 31)),
    ];
    final depenses = [
      _depense(montant: 12, date: DateTime(2026, 4, 1)),
      _depense(montant: 100, date: DateTime(2025, 4, 1)),
    ];

    test('agrégations de l’année, bornes respectées', () {
      final bilan = calculerBilanAnnuel(
        ventes: ventes,
        depenses: depenses,
        annee: 2026,
      );
      expect(bilan.articlesVendus, 3);
      expect(bilan.chiffreAffaires, 100);
      // Marges : 20 + 35 + 10 = 65 ; net réel 65 − 12 = 53.
      expect(bilan.benefice, 65);
      expect(bilan.depenses, 12);
      expect(bilan.beneficeNetReel, 53);
      expect(bilan.meilleurMois, 3);
      expect(bilan.beneficesParMois, hasLength(12));
      expect(bilan.beneficesParMois[2].montant, 55);
      expect(bilan.beneficesParMois[6].montant, 10);
      expect(bilan.beneficesParMois[0].montant, 0);
    });

    test('meilleures catégorie, plateforme et source', () {
      final bilan = calculerBilanAnnuel(
        ventes: ventes,
        depenses: depenses,
        annee: 2026,
      );
      expect(bilan.meilleureCategorie!.key, 'Chaussures');
      expect(bilan.meilleurePlateforme!.key, 'Leboncoin');
      expect(bilan.meilleureSource!.key, 'Vide-grenier Arras');
    });

    test('année vide propre', () {
      final bilan = calculerBilanAnnuel(
        ventes: ventes,
        depenses: depenses,
        annee: 2024,
      );
      expect(bilan.estVide, isTrue);
      expect(bilan.articlesVendus, 0);
      expect(bilan.meilleurMois, isNull);
      expect(bilan.meilleureCategorie, isNull);
      expect(bilan.beneficeNetReel, 0);
    });

    test('années disponibles triées, courante toujours présente', () {
      expect(
        anneesDisponibles(
          ventes: ventes,
          depenses: depenses,
          anneeCourante: 2026,
        ),
        [2026, 2025],
      );
      expect(
        anneesDisponibles(
          ventes: const [],
          depenses: const [],
          anneeCourante: 2026,
        ),
        [2026],
      );
    });

    test('texte partageable complet', () {
      final bilan = calculerBilanAnnuel(
        ventes: ventes,
        depenses: depenses,
        annee: 2026,
      );
      final texte = texteBilanAnnuel(bilan);
      expect(texte, contains('Mon année 2026'));
      expect(texte, contains('Bénéfice net réel'));
      expect(texte, contains('Meilleur mois'));
      expect(texte, contains('Chaussures'));
    });
  });
}
