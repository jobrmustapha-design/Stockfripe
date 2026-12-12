import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';
import 'package:stockfripe/features/compte/domain/boutiques.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';
import 'package:stockfripe/features/reglages/domain/export_csv.dart';
import 'package:stockfripe/features/reglages/domain/import_csv.dart';
import 'package:stockfripe/features/stock/domain/plan_baisses.dart';
import 'package:stockfripe/features/terrain/domain/historique_prix.dart';

Article _article({
  required int id,
  String nom = 'Veste en jean',
  String statut = 'en_vente',
  double prixAchat = 10,
  double? prixVenteVise = 40,
  DateTime? dateAchat,
  String plateforme = 'Vinted',
  String lieuAchat = 'Brocante de Lille',
}) => Article(
  id: id,
  nom: nom,
  categorie: 'Vêtements',
  dateAchat: dateAchat ?? DateTime(2026, 10, 1),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: statut,
  prixVenteVise: prixVenteVise,
  fraisEnvoiEstime: 3,
  autresFrais: 1,
  plateforme: plateforme,
  creeLe: dateAchat ?? DateTime(2026, 10, 1),
);

void main() {
  final maintenant = DateTime(2026, 12, 12);

  group('Sauvegarde complète v2 (V14)', () {
    test('aller-retour : état local et préférences enrichies', () {
      final json = encoderSauvegarde(
        articles: [_article(id: 1)],
        ventes: const [],
        profilsFrais: const [
          ProfilFrais(plateforme: 'Vinted', pourcentage: 0, fixe: 0),
        ],
        preferences: const {
          'compte_nom_boutique': 'Fripe de Léa',
          'objectif_mensuel': 300.0,
          'objectif_annuel': 4000.0,
          'couleur_accent': 'cyan',
          'taille_texte': 'grande',
        },
        etatLocal: const {
          'reposts_v1': '{"1":"2026-12-01T00:00:00.000"}',
          'historique_prix_v1': '{"1":[]}',
          'journal_article_v1': '{"1":[]}',
          'inventaire_v1': '{"coches":[1]}',
          'recherches_recentes_v1': '["veste"]',
          'plateformes_v1': '[]',
          'notifications_reglages_v1': '{}',
          'notifications_lues_v1': '["dormant-1"]',
          'boutiques_v1': '{"active":"principale","boutiques":[]}',
          'articles_boutique_v1': '{"1":"principale"}',
          'rappels_repost_v1': '[]',
          'contacts_v1': '[]',
          'ventes_acheteur_v1': '{"1":"contact_1"}',
          'articles_fournisseur_v1': '{"1":"contact_2"}',
          'depenses_boutique_v1': '{"1":"principale"}',
          'campagnes_soldes_v1': '[]',
          'objectifs_boutique_v1': '{"principale":500}',
          'cle_inconnue': 'ignorée à l’écriture',
        },
        maintenant: maintenant,
      );
      final decode = jsonDecode(json) as Map<String, Object?>;
      expect(decode['version'], 2);

      final relue = decoderSauvegarde(json);
      expect(relue.articles.single.nom, 'Veste en jean');
      expect(relue.preferences['objectif_annuel'], 4000.0);
      expect(relue.preferences['couleur_accent'], 'cyan');
      expect(relue.preferences['taille_texte'], 'grande');
      expect(relue.etatLocal.length, clesEtatLocalSauvegarde.length);
      expect(relue.etatLocal['reposts_v1'], contains('2026-12-01'));
      expect(relue.etatLocal.containsKey('cle_inconnue'), isFalse);
    });

    test('ancienne sauvegarde v1 restaurable, état local vide', () {
      const ancienne = '''
{
  "application": "StockFripe",
  "version": 1,
  "exporteLe": "2026-12-01T10:00:00.000",
  "articles": [{
    "id": 7, "nom": "Sac cuir", "categorie": "Accessoires",
    "dateAchat": "2026-11-01T00:00:00.000", "prixAchat": 15.0,
    "lieuAchat": "Vide-grenier", "statut": "en_stock",
    "prixVenteVise": 45.0, "fraisEnvoiEstime": 0.0,
    "autresFrais": 0.0, "plateforme": "Vinted",
    "photoPath": null, "creeLe": "2026-11-01T00:00:00.000"
  }],
  "ventes": [],
  "profilsFrais": [],
  "preferences": {"compte_nom_boutique": "Ancienne boutique"}
}''';
      final relue = decoderSauvegarde(ancienne);
      expect(relue.articles.single.id, 7);
      expect(relue.depenses, isEmpty);
      expect(relue.etatLocal, isEmpty);
      expect(relue.preferences['compte_nom_boutique'], 'Ancienne boutique');
    });

    test('corruption de l’état local rejetée tout-ou-rien', () {
      final json = encoderSauvegarde(
        articles: const [],
        ventes: const [],
        profilsFrais: const [],
        preferences: const {},
        etatLocal: const {'reposts_v1': '{}'},
        maintenant: maintenant,
      );
      final corrompu = json.replaceFirst(
        '"reposts_v1": "{}"',
        '"reposts_v1": 42',
      );
      expect(
        () => decoderSauvegarde(corrompu),
        throwsA(isA<FormatException>()),
      );
      final pasObjet = json.replaceFirst(
        RegExp(r'"etatLocal": \{[^}]*\}'),
        '"etatLocal": "texte"',
      );
      expect(
        () => decoderSauvegarde(pasObjet),
        throwsA(isA<FormatException>()),
      );
    });

    test('clé hors liste blanche ignorée, version future rejetée', () {
      const avecInconnue = '''
{"application":"StockFripe","version":2,"articles":[],"ventes":[],
 "profilsFrais":[],"preferences":{},
 "etatLocal":{"reposts_v1":"{}","mot_de_passe":"secret"}}''';
      final relue = decoderSauvegarde(avecInconnue);
      expect(relue.etatLocal.keys, ['reposts_v1']);

      const future =
          '{"application":"StockFripe","version":3,"articles":[],'
          '"ventes":[],"profilsFrais":[],"preferences":{}}';
      expect(() => decoderSauvegarde(future), throwsA(isA<FormatException>()));
    });
  });

  group('Profils boutiques (V14)', () {
    test('migration douce depuis l’ancien nom unique', () {
      final etat = EtatBoutiques.depuisNomExistant('Fripe de Léa');
      expect(etat.boutiques.length, 1);
      expect(etat.active.nom, 'Fripe de Léa');
      expect(
        EtatBoutiques.depuisNomExistant(null).active.nomAffiche,
        'Ma boutique',
      );
    });

    test('ajouter active, modifier, activer, supprimer', () {
      var etat = EtatBoutiques.depuisNomExistant('Principale');
      etat = etat.ajouter(
        nom: 'Brocante du dimanche',
        ville: 'Lille',
        nouvelId: 'b2',
      );
      expect(etat.boutiques.length, 2);
      expect(etat.active.nom, 'Brocante du dimanche');
      expect(etat.active.ville, 'Lille');

      etat = etat.modifier('b2', nom: 'Dimanche fripe', couleur: 0xFFDB2777);
      expect(etat.active.nom, 'Dimanche fripe');
      expect(etat.active.couleur, 0xFFDB2777);

      etat = etat.activer('principale');
      expect(etat.active.nom, 'Principale');

      // Supprimer l'active : la restante devient active.
      etat = etat.supprimer('principale');
      expect(etat.boutiques.length, 1);
      expect(etat.active.id, 'b2');

      // Jamais moins d'une boutique.
      etat = etat.supprimer('b2');
      expect(etat.boutiques.length, 1);

      // Nom vide refusé à la création.
      expect(etat.ajouter(nom: '  ', nouvelId: 'b3').boutiques.length, 1);
    });

    test('aller-retour JSON et lecture tolérante', () {
      final etat = EtatBoutiques.depuisNomExistant('A')
          .ajouter(nom: 'B', ville: 'Arras', nouvelId: 'b2');
      final relue = decoderBoutiques(encoderBoutiques(etat));
      expect(relue!.boutiques.length, 2);
      expect(relue.active.nom, 'B');
      expect(decoderBoutiques('pas du json'), isNull);
      expect(decoderBoutiques(null), isNull);
      expect(decoderBoutiques('{"boutiques":[]}'), isNull);
    });
  });

  group('Plan de baisses en lot (V14)', () {
    test('paliers par ancienneté et marge estimée', () {
      final lignes = construirePlanBaisses(
        articles: [
          _article(id: 1, dateAchat: DateTime(2026, 11, 5)), // 37 j
          _article(id: 2, dateAchat: DateTime(2026, 10, 5)), // 68 j
          _article(id: 3, dateAchat: DateTime(2026, 8, 20)), // 114 j
        ],
        maintenant: maintenant,
        profilsFrais: const [
          ProfilFrais(plateforme: 'Vinted', pourcentage: 0.05, fixe: 0),
        ],
      );
      expect(lignes.length, 3);
      // Trié du plus ancien au plus récent.
      expect(lignes.map((l) => l.article.id), [3, 2, 1]);
      expect(lignes[0].prixSuggere, closeTo(32, 0.001)); // −20 %
      expect(lignes[1].prixSuggere, closeTo(34, 0.001)); // −15 %
      expect(lignes[2].prixSuggere, closeTo(36, 0.001)); // −10 %
      // Marge : 36 − 10 achat − 1,80 frais − 3 envoi − 1 autres.
      expect(lignes[2].margeEstimee, closeTo(20.2, 0.001));
    });

    test('exclusions : récent, vendu, sans prix, baissé récemment', () {
      final historique = <int, List<ChangementPrix>>{
        5: [
          ChangementPrix(
            date: DateTime(2026, 12, 6), // il y a 6 jours
            ancienPrix: 50,
            nouveauPrix: 40,
            source: SourceChangementPrix.baisseDormant,
          ),
        ],
        6: [
          ChangementPrix(
            date: DateTime(2026, 11, 20), // il y a 22 jours
            ancienPrix: 50,
            nouveauPrix: 40,
            source: SourceChangementPrix.baisseDormant,
          ),
        ],
      };
      final lignes = construirePlanBaisses(
        articles: [
          _article(id: 1, dateAchat: DateTime(2026, 12, 1)), // 11 j
          _article(id: 2, statut: 'vendu'),
          _article(id: 3, prixVenteVise: null),
          _article(id: 5),
          _article(id: 6),
        ],
        maintenant: maintenant,
        historiquePrix: historique,
      );
      expect(lignes.map((l) => l.article.id), [6]);
    });
  });

  group('Export stock CSV (V14)', () {
    test('colonnes, échappement, décimales FR, dates ISO', () {
      final csv = genererCsvStock(
        [
          _article(id: 1, nom: 'Veste "vintage"; cuir'),
          _article(id: 2, statut: 'vendu', nom: 'Sac'),
        ],
        [
          Vente(
            id: 1,
            articleId: 2,
            prixReel: 55.5,
            dateVente: DateTime(2026, 12, 10),
            fraisReels: 2.25,
            plateforme: 'Vinted',
          ),
        ],
      );
      final lignes = csv.split('\n');
      expect(lignes.first, enteteCsvStock);
      expect(lignes.length, 3);
      expect(lignes[1], contains('"Veste ""vintage""; cuir"'));
      expect(lignes[1], contains('10,00;2026-10-01;40,00'));
      expect(lignes[1], contains('SF-0001'));
      expect(lignes[2], contains('Vendu'));
      expect(lignes[2], contains('2026-12-10;55,50;2,25'));
    });

    test('réimportable par l’import d’articles existant', () {
      final csv = genererCsvStock([
        _article(id: 1),
        _article(id: 2, nom: 'Sac cuir'),
      ], const []);
      final resultat = analyserCsvArticles(csv, maintenant);
      expect(resultat.erreurs, isEmpty);
      expect(resultat.articles.length, 2);
      expect(resultat.articles.first.nom, 'Veste en jean');
      expect(resultat.articles.first.prixAchat, 10);
      expect(resultat.articles.first.prixVenteVise, 40);
      expect(resultat.articles.first.plateforme, 'Vinted');
      expect(resultat.articles.first.lieuAchat, 'Brocante de Lille');
      expect(resultat.articles.first.dateAchat, DateTime(2026, 10, 1));
    });
  });
}
