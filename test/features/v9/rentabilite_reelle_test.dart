import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';
import 'package:stockfripe/features/calcul/domain/prix_psychologiques.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';
import 'package:stockfripe/features/dashboard/domain/insights.dart';
import 'package:stockfripe/features/dashboard/domain/rentabilite_sources.dart';
import 'package:stockfripe/features/depenses/domain/depense.dart';
import 'package:stockfripe/features/reglages/domain/export_csv.dart';

import '../../helpers.dart';

Depense depense({
  int id = 1,
  String libelle = 'Cartons',
  double montant = 10,
  DateTime? date,
  String categorie = 'emballage',
}) => Depense(
  id: id,
  libelle: libelle,
  montant: montant,
  date: date ?? DateTime(2026, 12, 5),
  categorie: categorie,
  note: '',
  creeLe: DateTime(2026, 12, 5),
);

Article article({
  required int id,
  String lieuAchat = '',
  double prixAchat = 10,
  String statut = 'en_stock',
}) => Article(
  id: id,
  nom: 'Article $id',
  categorie: 'Divers',
  dateAchat: DateTime(2026, 11, 1),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: statut,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: 'Vinted',
  creeLe: DateTime(2026, 11, 1),
);

VenteAvecArticle vente(Article a, double prixReel, double fraisReels) =>
    VenteAvecArticle(
      vente: Vente(
        id: a.id,
        articleId: a.id,
        prixReel: prixReel,
        dateVente: DateTime(2026, 12, 10),
        fraisReels: fraisReels,
        plateforme: 'Vinted',
      ),
      article: a,
    );

void main() {
  group('dépenses annexes (étape 19)', () {
    final maintenant = DateTime(2026, 12, 12);
    final depenses = [
      depense(id: 1, montant: 12, date: DateTime(2026, 12, 2)),
      depense(
        id: 2,
        montant: 30,
        date: DateTime(2026, 12, 20),
        categorie: 'stand_brocante',
      ),
      depense(id: 3, montant: 99, date: DateTime(2026, 11, 15)),
      depense(id: 4, montant: 5, date: DateTime(2025, 12, 1)),
    ];

    test('totaux mois et année bornés au calendrier', () {
      expect(totalDepensesMois(depenses, maintenant), 42);
      expect(totalDepensesAnnee(depenses, 2026), 141);
      expect(totalDepensesMois(const [], maintenant), 0);
    });

    test('bénéfice net réel = bénéfice ventes − dépenses du mois', () {
      expect(
        beneficeNetReelMois(
          beneficeVentesMois: 100,
          depenses: depenses,
          maintenant: maintenant,
        ),
        58,
      );
      // Peut devenir négatif : c'est l'information utile.
      expect(
        beneficeNetReelMois(
          beneficeVentesMois: 20,
          depenses: depenses,
          maintenant: maintenant,
        ),
        -22,
      );
    });

    test('totaux par catégorie triés, mois seulement', () {
      final lignes = totauxDepensesParCategorie(depenses, maintenant);
      expect(lignes.length, 2);
      expect(lignes.first.categorie, CategorieDepense.standBrocante);
      expect(lignes.first.total, 30);
      expect(lignes.last.categorie, CategorieDepense.emballage);
      expect(lignes.last.nombre, 1);
    });

    test('catégories : codes, libellés, repli autre', () {
      expect(CategorieDepense.depuisCode('deplacement').libelle, 'Déplacement');
      expect(CategorieDepense.depuisCode('inconnue'), CategorieDepense.autre);
      expect(CategorieDepense.values.length, 5);
    });

    test('validation de saisie', () {
      expect(validerDepense(libelle: ' ', montant: 10), isNotNull);
      expect(validerDepense(libelle: 'Cartons', montant: null), isNotNull);
      expect(validerDepense(libelle: 'Cartons', montant: 0), isNotNull);
      expect(validerDepense(libelle: 'Cartons', montant: -3), isNotNull);
      expect(validerDepense(libelle: 'Cartons', montant: 4.5), isNull);
    });

    test('CRUD Drift : ajout, lecture triée, modification, suppression',
        () async {
      final base = baseEnMemoire();
      addTearDown(base.close);
      final id1 = await base.ajouterDepense(
        DepensesCompanion.insert(
          libelle: 'Cartons',
          montant: 12,
          date: DateTime(2026, 12, 2),
          categorie: const Value('emballage'),
        ),
      );
      await base.ajouterDepense(
        DepensesCompanion.insert(
          libelle: 'Stand',
          montant: 30,
          date: DateTime(2026, 12, 10),
          categorie: const Value('stand_brocante'),
          note: const Value('Brocante du dimanche'),
        ),
      );
      var liste = await base.observerDepenses().first;
      expect(liste.length, 2);
      expect(liste.first.libelle, 'Stand'); // plus récente d'abord

      final cartons = liste.firstWhere((d) => d.id == id1);
      await base.modifierDepense(
        DepensesCompanion(
          id: Value(id1),
          libelle: const Value('Cartons et scotch'),
          montant: const Value(15),
          date: Value(cartons.date),
          categorie: Value(cartons.categorie),
          note: Value(cartons.note),
          creeLe: Value(cartons.creeLe),
        ),
      );
      liste = await base.toutesDepenses();
      expect(liste.firstWhere((d) => d.id == id1).montant, 15);

      await base.supprimerDepense(id1);
      expect((await base.toutesDepenses()).length, 1);

      await base.toutEffacer();
      expect(await base.toutesDepenses(), isEmpty);
    });

    test('migration v1 → v2 : données existantes intactes', () async {
      final dossier = await Directory.systemTemp.createTemp('stockfripe_v9');
      addTearDown(() => dossier.delete(recursive: true));
      final fichier = File('${dossier.path}/base.sqlite');

      // Base « v1 » : schéma actuel moins la table depenses,
      // user_version forcé à 1, avec des données réelles dedans.
      var base = BaseDeDonnees.pourTests(NativeDatabase(fichier));
      final articleId = await base.ajouterArticle(
        ArticlesCompanion.insert(
          nom: 'Veste en jean',
          dateAchat: DateTime(2026, 11, 2),
          prixAchat: 12,
          lieuAchat: const Value('Brocante de Lille'),
        ),
      );
      await base.marquerVendu(
        articleId: articleId,
        prixReel: 35,
        dateVente: DateTime(2026, 12, 5),
        fraisReels: 2,
        plateforme: 'Vinted',
      );
      await base.customStatement('DROP TABLE depenses');
      await base.customStatement('PRAGMA user_version = 1');
      await base.close();

      // Réouverture : la migration doit créer depenses sans toucher
      // aux articles, ventes et profils.
      base = BaseDeDonnees.pourTests(NativeDatabase(fichier));
      addTearDown(base.close);
      expect(base.schemaVersion, 2);
      final articles = await base.tousArticles();
      expect(articles.single.nom, 'Veste en jean');
      expect((await base.toutesVentes()).single.prixReel, 35);
      expect((await base.observerProfils().first).length, 12);
      expect(await base.toutesDepenses(), isEmpty);
      // Et la nouvelle table est utilisable immédiatement.
      await base.ajouterDepense(
        DepensesCompanion.insert(
          libelle: 'Essence',
          montant: 20,
          date: DateTime(2026, 12, 6),
          categorie: const Value('deplacement'),
        ),
      );
      expect((await base.toutesDepenses()).single.libelle, 'Essence');
    });
  });

  group('sauvegarde JSON avec dépenses (étape 19)', () {
    test('aller-retour avec dépenses', () {
      final json = encoderSauvegarde(
        articles: const [],
        ventes: const [],
        profilsFrais: const [],
        preferences: const {},
        maintenant: DateTime(2026, 12, 12),
        depenses: [depense(id: 4, montant: 7.5)],
      );
      final relue = decoderSauvegarde(json);
      expect(relue.depenses.single.libelle, 'Cartons');
      expect(relue.depenses.single.montant, 7.5);
      expect(relue.resume, contains('1 dépense'));
    });

    test('ancienne sauvegarde sans dépenses : lisible, liste vide', () {
      final relue = decoderSauvegarde(
        '{"application":"StockFripe","version":1,'
        '"exporteLe":"2026-12-01T10:00:00.000",'
        '"articles":[],"ventes":[],"profilsFrais":[],"preferences":{}}',
      );
      expect(relue.depenses, isEmpty);
    });

    test('dépenses en double rejetées', () {
      final json = encoderSauvegarde(
        articles: const [],
        ventes: const [],
        profilsFrais: const [],
        preferences: const {},
        maintenant: DateTime(2026, 12, 12),
        depenses: [depense(id: 1), depense(id: 1, libelle: 'Autre')],
      );
      expect(() => decoderSauvegarde(json), throwsA(isA<FormatException>()));
    });
  });

  group('rentabilité par source (étape 19)', () {
    test('source déduite du lieu, lots compris', () {
      expect(sourceDepuisLieu('Brocante de Lille'), 'Brocante de Lille');
      expect(sourceDepuisLieu('  '), sourceSansLieu);
      expect(
        sourceDepuisLieu('Lot : Vide-maison — Brocante de Lille'),
        'Brocante de Lille',
      );
      expect(sourceDepuisLieu('Lot : Vide-maison'), 'Lot : Vide-maison');
    });

    test('regroupement, bénéfice, taux de vente, tri', () {
      final a1 = article(id: 1, lieuAchat: 'Brocante', prixAchat: 10);
      final a2 = article(id: 2, lieuAchat: 'Brocante', prixAchat: 20);
      final a3 = article(
        id: 3,
        lieuAchat: 'Lot : Grenier — Emmaüs',
        prixAchat: 5,
      );
      final a4 = article(id: 4, lieuAchat: '', prixAchat: 8);
      final sources = calculerRentabiliteSources(
        [a1, a2, a3, a4],
        [vente(a1, 30, 2), vente(a3, 25, 0)],
      );
      expect(sources.length, 3);
      // Emmaüs : marge 20, devant Brocante : marge 18.
      expect(sources.first.source, 'Emmaüs');
      expect(sources.first.beneficeRealise, 20);
      expect(sources.first.tauxVente, 1);
      final brocante = sources[1];
      expect(brocante.source, 'Brocante');
      expect(brocante.articlesAchetes, 2);
      expect(brocante.articlesVendus, 1);
      expect(brocante.capitalInvesti, 30);
      expect(brocante.beneficeRealise, 18);
      expect(brocante.tauxVente, 0.5);
      expect(sources.last.source, sourceSansLieu);
      expect(sources.last.beneficeRealise, 0);
    });

    test('limite et état vide', () {
      expect(calculerRentabiliteSources(const [], const []), isEmpty);
      final articles = [
        for (var i = 1; i <= 8; i++) article(id: i, lieuAchat: 'Lieu $i'),
      ];
      expect(calculerRentabiliteSources(articles, const []).length, 5);
      expect(
        calculerRentabiliteSources(articles, const [], limite: 3).length,
        3,
      );
    });
  });

  group('prix psychologiques (étape 19)', () {
    test('exemple canonique autour de 22 €', () {
      expect(prixPsychologiques(22), [19.99, 20, 24.99]);
      expect(prixPsychologiques(20), [19.99, 20, 24.99]);
      expect(prixPsychologiques(20.4), [19.99, 20, 24.99]);
    });

    test('magnitudes et pas', () {
      expect(pasPrixPsychologique(5), 1);
      expect(pasPrixPsychologique(25), 5);
      expect(pasPrixPsychologique(120), 10);
      expect(pasPrixPsychologique(450), 50);
      expect(pasPrixPsychologique(2500), 100);
      expect(prixPsychologiques(7.5), [6.99, 7, 7.99]);
      expect(prixPsychologiques(115), [109.99, 110, 119.99]);
      expect(prixPsychologiques(430), [399.99, 400, 449.99]);
    });

    test('bornes : jamais négatif, zéro ou invalide = rien', () {
      expect(prixPsychologiques(0), isEmpty);
      expect(prixPsychologiques(-5), isEmpty);
      expect(prixPsychologiques(double.nan), isEmpty);
      expect(prixPsychologiques(double.infinity), isEmpty);
      // Petit prix : seules les suggestions positives survivent.
      expect(prixPsychologiques(0.4), [0.99]);
      for (final prix in <double>[0.1, 1, 3.33, 9.99, 49.99, 999]) {
        expect(prixPsychologiques(prix).every((p) => p > 0), isTrue);
      }
    });

    test('marge recalculée pour chaque suggestion', () {
      final suggestions = suggestionsPrixPsychologiques(
        const EntreeCalcul(
          prixAchat: 8,
          prixVente: 22,
          fraisEnvoi: 3,
          autresFrais: 0,
          profil: ProfilFrais(plateforme: 'Vinted', pourcentage: 0.1, fixe: 0),
        ),
      );
      expect(suggestions.map((s) => s.prix), [19.99, 20, 24.99]);
      // 19,99 − 8 − 3 − 1,999 = 6,991
      expect(suggestions.first.margeNette, closeTo(6.991, 0.001));
      expect(suggestions.first.ecartAvecVise, closeTo(-2.01, 0.001));
      // 24,99 − 8 − 3 − 2,499 = 11,491
      expect(suggestions.last.margeNette, closeTo(11.491, 0.001));
    });
  });

  group('rapport et livre des recettes enrichis (étape 19)', () {
    final maintenant = DateTime(2026, 12, 12);

    test('rapport mensuel avec dépenses et bénéfice net réel', () {
      final a = article(id: 1, prixAchat: 10, statut: 'vendu');
      final rapport = rapportMensuelTexte(
        ventes: [vente(a, 45, 5)],
        articles: [a],
        maintenant: maintenant,
        depenses: [depense(montant: 12, date: DateTime(2026, 12, 3))],
      );
      expect(rapport, contains('Dépenses annexes du mois'));
      expect(rapport, contains('12,00 €'));
      // Bénéfice 30 − dépenses 12 = 18 net réel.
      expect(rapport, contains('Bénéfice net réel : 18,00 €'));
    });

    test('rapport sans dépenses : format inchangé', () {
      final a = article(id: 1, prixAchat: 10, statut: 'vendu');
      final rapport = rapportMensuelTexte(
        ventes: [vente(a, 45, 5)],
        articles: [a],
        maintenant: maintenant,
      );
      expect(rapport, isNot(contains('Dépenses annexes')));
      expect(rapport, isNot(contains('net réel')));
    });

    test('livre des recettes : section dépenses triée', () {
      final a = article(id: 1, prixAchat: 10, statut: 'vendu');
      final csv = genererCsvLivreRecettes(
        [vente(a, 45, 5)],
        depenses: [
          depense(id: 2, libelle: 'Stand', montant: 30, date: DateTime(2026, 12, 6), categorie: 'stand_brocante'),
          depense(id: 1, montant: 12, date: DateTime(2026, 12, 2)),
        ],
      );
      final lignes = csv.split('\n');
      expect(lignes.first, enteteCsvLivreRecettes);
      expect(csv, contains('Dépenses annexes'));
      expect(csv, contains(enteteCsvDepenses));
      expect(csv.indexOf('02/12/2026'), lessThan(csv.indexOf('06/12/2026')));
      expect(csv, contains('Stand brocante'));
      expect(csv, contains('30,00'));
    });

    test('livre des recettes sans dépenses : format inchangé', () {
      final a = article(id: 1, prixAchat: 10, statut: 'vendu');
      final csv = genererCsvLivreRecettes([vente(a, 45, 5)]);
      expect(csv, isNot(contains('Dépenses annexes')));
      expect(csv.split('\n').length, 2);
    });
  });
}
