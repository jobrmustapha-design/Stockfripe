import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/partage/application/rapport_pdf.dart';
import 'package:stockfripe/features/partage/domain/carte_bilan.dart';
import 'package:stockfripe/features/partage/domain/import_ventes_csv.dart';
import 'package:stockfripe/features/partage/domain/journal_article.dart';
import 'package:stockfripe/features/partage/domain/rapport_mensuel.dart';
import 'package:stockfripe/features/terrain/domain/historique_prix.dart';

VenteAvecArticle _vente({
  required int id,
  String nom = 'Veste en jean',
  double prixReel = 30,
  double prixAchat = 10,
  double fraisReels = 2,
  String plateforme = 'Vinted',
  DateTime? dateVente,
}) => VenteAvecArticle(
  vente: Vente(
    id: id,
    articleId: id,
    prixReel: prixReel,
    dateVente: dateVente ?? DateTime(2026, 12, 10),
    fraisReels: fraisReels,
    plateforme: plateforme,
  ),
  article: Article(
    id: id,
    nom: nom,
    categorie: 'Vêtements',
    dateAchat: DateTime(2026, 11, 1),
    prixAchat: prixAchat,
    lieuAchat: 'Brocante',
    statut: 'vendu',
    prixVenteVise: 35,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: plateforme,
    creeLe: DateTime(2026, 11, 1),
  ),
);

Depense _depense({
  required int id,
  double montant = 5,
  DateTime? date,
  String libelle = 'Emballage',
}) => Depense(
  id: id,
  libelle: libelle,
  montant: montant,
  date: date ?? DateTime(2026, 12, 5),
  categorie: 'emballage',
  note: '',
  creeLe: DateTime(2026, 12, 5),
);

void main() {
  final maintenant = DateTime(2026, 12, 12);

  group('import CSV de ventes (étape 23)', () {
    test('lignes valides FR : séparateur ; décimales virgule, en-tête', () {
      final r = analyserCsvVentes(
        'nom;prix_vente;date_vente;plateforme;prix_achat;frais\n'
        'Veste en jean;32,50;10/12/2026;Vinted;12;1,50\n'
        'Robe été;25;2026-12-11;Leboncoin;;',
        maintenant,
      );
      expect(r.invalides, isEmpty);
      expect(r.doublons, isEmpty);
      expect(r.ventes, hasLength(2));
      expect(r.ventes.first.prixVente, 32.50);
      expect(r.ventes.first.dateVente, DateTime(2026, 12, 10));
      expect(r.ventes.first.marge, closeTo(19, 0.001));
      expect(r.ventes.last.prixAchat, 0);
      expect(r.ventes.last.frais, 0);
    });

    test('séparateur virgule et décimales point, date absente', () {
      final r = analyserCsvVentes('Casquette,15.50,,eBay,4,0.50', maintenant);
      expect(r.ventes, hasLength(1));
      expect(r.ventes.single.prixVente, 15.50);
      expect(r.ventes.single.dateVente, maintenant);
    });

    test('lignes invalides listées avec raisons', () {
      final r = analyserCsvVentes(
        ';20;10/12/2026;Vinted\n'
        'Sac;abc;10/12/2026;Vinted\n'
        'Sac;20;32/13/2026;Vinted\n'
        'Sac;20;10/12/2026;Vinted;-3\n'
        'Sac;20;10/12/2026;Vinted;5;-1',
        maintenant,
      );
      expect(r.ventes, isEmpty);
      expect(r.invalides, hasLength(5));
      expect(r.invalides.first.raison, contains('nom manquant'));
      expect(r.invalides[1].raison, contains('prix de vente invalide'));
      expect(r.invalides[2].raison, contains('date invalide'));
    });

    test('doublons : base existante et répétition dans le fichier', () {
      final r = analyserCsvVentes(
        'Veste en jean;30;10/12/2026;Vinted;10;2\n'
        'Robe;25;11/12/2026;Vinted;8;0\n'
        'robe;25,00;11/12/2026;Leboncoin;8;0',
        maintenant,
        ventesExistantes: [
          (
            nom: 'Veste en jean',
            dateVente: DateTime(2026, 12, 10),
            prixVente: 30,
          ),
        ],
      );
      expect(r.ventes, hasLength(1));
      expect(r.doublons, hasLength(2));
      expect(r.totalIgnorees, 2);
    });
  });

  group('carte bilan partageable (étape 23)', () {
    test('agrégats du mois, meilleure plateforme, objectif, texte', () {
      final contenu = calculerCarteBilan(
        ventes: [
          _vente(id: 1, prixReel: 30, prixAchat: 10, fraisReels: 2),
          _vente(
            id: 2,
            nom: 'Robe',
            prixReel: 20,
            prixAchat: 5,
            fraisReels: 0,
            plateforme: 'Leboncoin',
          ),
          _vente(id: 3, dateVente: DateTime(2026, 11, 20)),
        ],
        depenses: [
          _depense(id: 1, montant: 3),
          _depense(id: 2, montant: 50, date: DateTime(2026, 11, 5)),
        ],
        maintenant: maintenant,
        objectifMensuel: 66,
        nomBoutique: 'Ma friperie',
      );
      expect(contenu.titre, 'décembre 2026');
      expect(contenu.nombreVentes, 2);
      expect(contenu.chiffreAffaires, 50);
      expect(contenu.beneficeVentes, 33);
      expect(contenu.depensesMois, 3);
      expect(contenu.beneficeNetReel, 30);
      expect(contenu.meilleurePlateforme, 'Vinted');
      expect(contenu.progressionObjectif, closeTo(0.5, 0.001));
      expect(contenu.textePartage, contains('Bénéfice net réel'));
      expect(contenu.textePartage, isNot(contains('Veste en jean')));
    });

    test('mois vide : aucun objectif, aucune plateforme', () {
      final contenu = calculerCarteBilan(
        ventes: const [],
        depenses: const [],
        maintenant: maintenant,
      );
      expect(contenu.aDesVentes, isFalse);
      expect(contenu.meilleurePlateforme, isNull);
      expect(contenu.progressionObjectif, isNull);
      expect(contenu.beneficeNetReel, 0);
    });
  });

  group('journal article (étape 23)', () {
    test('ajout trié, doublon strict ignoré, plafond', () {
      var journal = <int, List<EvenementArticle>>{};
      journal = ajouterEvenementJournal(
        journal,
        articleId: 1,
        type: TypeEvenementArticle.creation,
        detail: 'Article créé',
        date: DateTime(2026, 12, 1, 10),
      );
      journal = ajouterEvenementJournal(
        journal,
        articleId: 1,
        type: TypeEvenementArticle.repost,
        detail: 'Annonce repostée',
        date: DateTime(2026, 12, 5, 10),
      );
      final avant = journal;
      journal = ajouterEvenementJournal(
        journal,
        articleId: 1,
        type: TypeEvenementArticle.repost,
        detail: 'Annonce repostée',
        date: DateTime(2026, 12, 5, 10, 0, 1),
      );
      expect(identical(journal, avant), isTrue);
      expect(journal[1]!.first.type, TypeEvenementArticle.repost);
      for (var i = 0; i < 60; i++) {
        journal = ajouterEvenementJournal(
          journal,
          articleId: 2,
          type: TypeEvenementArticle.modification,
          detail: 'Changement $i',
          date: DateTime(2026, 12, 1).add(Duration(minutes: i)),
        );
      }
      expect(journal[2], hasLength(nombreEvenementsJournalMax));
    });

    test('JSON aller-retour et lecture tolérante', () {
      final journal = ajouterEvenementJournal(
        const {},
        articleId: 7,
        type: TypeEvenementArticle.vente,
        detail: 'Vendu 30,00 € sur Vinted',
        date: DateTime(2026, 12, 10),
      );
      final relu = decoderJournalArticles(encoderJournalArticles(journal));
      expect(relu[7]!.single.type, TypeEvenementArticle.vente);
      expect(decoderJournalArticles('pas du json'), isEmpty);
      expect(decoderJournalArticles('{"x": [], "3": [42]}'), isEmpty);
      expect(decoderJournalArticles(null), isEmpty);
    });

    test('fusion avec historique des prix sans doublon', () {
      final chronologie = fusionnerJournalEtPrix(
        evenements: [
          EvenementArticle(
            date: DateTime(2026, 12, 1),
            type: TypeEvenementArticle.creation,
            detail: 'Article créé',
          ),
        ],
        changementsPrix: [
          ChangementPrix(
            date: DateTime(2026, 12, 3),
            ancienPrix: 35,
            nouveauPrix: 30,
            source: SourceChangementPrix.baisseDormant,
          ),
        ],
        formaterPrix: (v) => v == null ? '—' : '${v.toStringAsFixed(0)} €',
      );
      expect(chronologie, hasLength(2));
      expect(chronologie.first.type, TypeEvenementArticle.prixVise);
      expect(chronologie.first.detail, contains('35 € → 30 €'));
    });
  });

  group('rapport mensuel PDF (étape 23)', () {
    test('données : synthèse, listes triées, DAC7, nom de fichier', () {
      final rapport = calculerRapportMensuel(
        ventes: [
          _vente(id: 1, dateVente: DateTime(2026, 12, 2)),
          _vente(
            id: 2,
            nom: 'Robe',
            prixReel: 20,
            prixAchat: 5,
            fraisReels: 0,
            plateforme: 'Leboncoin',
            dateVente: DateTime(2026, 12, 11),
          ),
          _vente(id: 3, dateVente: DateTime(2026, 11, 20)),
        ],
        depenses: [
          _depense(id: 1, montant: 3),
          _depense(id: 2, montant: 50, date: DateTime(2026, 11, 5)),
        ],
        maintenant: maintenant,
      );
      expect(rapport.nombreVentes, 2);
      expect(rapport.chiffreAffaires, 50);
      expect(rapport.panierMoyen, 25);
      expect(rapport.beneficeVentes, 33);
      expect(rapport.totalDepenses, 3);
      expect(rapport.beneficeNetReel, 30);
      expect(rapport.ventes.first.nom, 'Robe');
      expect(rapport.depenses, hasLength(1));
      expect(rapport.compteursDac7, hasLength(2));
      expect(rapport.nomFichierPdf, 'rapport_stockfripe_2026_12.pdf');
      expect(DonneesRapportMensuel.mentionDac7, contains('indicatifs'));
    });

    test('génération PDF : octets PDF valides, mois vide compris', () async {
      final rapport = calculerRapportMensuel(
        ventes: [_vente(id: 1)],
        depenses: [_depense(id: 1)],
        maintenant: maintenant,
        nomBoutique: 'Ma friperie',
      );
      final octets = await genererRapportPdf(rapport);
      expect(octets.length, greaterThan(1000));
      expect(String.fromCharCodes(octets.take(4)), '%PDF');
      final vide = await genererRapportPdf(
        calculerRapportMensuel(
          ventes: const [],
          depenses: const [],
          maintenant: maintenant,
        ),
      );
      expect(String.fromCharCodes(vide.take(4)), '%PDF');
    });
  });
}
