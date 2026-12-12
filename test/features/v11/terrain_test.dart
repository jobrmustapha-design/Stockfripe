import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/terrain/domain/historique_prix.dart';
import 'package:stockfripe/features/terrain/domain/inventaire.dart';
import 'package:stockfripe/features/terrain/domain/recherche_globale.dart';

Article _article({
  required int id,
  String nom = 'Veste en jean',
  String categorie = 'Vêtements',
  String lieuAchat = 'Brocante de Lille',
  double prixAchat = 10,
  String statut = 'en_stock',
  String plateforme = 'Vinted',
}) => Article(
  id: id,
  nom: nom,
  categorie: categorie,
  dateAchat: DateTime(2026, 12, 1),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: statut,
  prixVenteVise: 25,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: plateforme,
  creeLe: DateTime(2026, 12, 1),
);

VenteAvecArticle _vente({required int id}) => VenteAvecArticle(
  vente: Vente(
    id: id,
    articleId: id,
    prixReel: 30,
    dateVente: DateTime(2026, 12, 10),
    fraisReels: 2,
    plateforme: 'Vinted',
  ),
  article: _article(id: id, nom: 'Chaussures cuir', statut: 'vendu'),
);

Depense _depense({required int id, String libelle = 'Cartons'}) => Depense(
  id: id,
  libelle: libelle,
  montant: 12,
  date: DateTime(2026, 12, 5),
  categorie: 'emballage',
  note: '',
  creeLe: DateTime(2026, 12, 5),
);

void main() {
  group('mode inventaire (étape 21)', () {
    final articles = [
      _article(id: 1, prixAchat: 10),
      _article(id: 2, nom: 'Lampe', categorie: 'Maison', prixAchat: 20),
      _article(id: 3, nom: 'Vendu', statut: 'vendu', prixAchat: 99),
    ];

    test('progression sur les actifs, ids vendus ignorés', () {
      const session = SessionInventaire(trouves: {1, 3});
      final p = progressionInventaire(session, articles);
      expect(p.trouves, 1);
      expect(p.total, 2);
      expect(p.fraction, 0.5);
      expect(
        progressionInventaire(const SessionInventaire(), const []).fraction,
        1,
      );
    });

    test('écarts : manquants et capital concerné', () {
      const session = SessionInventaire(trouves: {1});
      expect(manquantsInventaire(session, articles).map((a) => a.id), [2]);
      expect(capitalManquantInventaire(session, articles), 20);
    });

    test('basculer coche, décoche et démarre la session', () {
      final debut = DateTime(2026, 12, 12, 9);
      var session = const SessionInventaire().basculer(1, maintenant: debut);
      expect(session.trouves, {1});
      expect(session.debut, debut);
      session = session.basculer(1);
      expect(session.trouves, isEmpty);
      expect(session.debut, debut);
    });

    test('filtres restants/trouvés et recherche code + accents', () {
      const session = SessionInventaire(trouves: {2});
      List<int> ids(FiltreInventaire f, [String r = '']) => filtrerInventaire(
        session: session,
        articles: articles,
        filtre: f,
        recherche: r,
      ).map((a) => a.id).toList();
      expect(ids(FiltreInventaire.tous), [1, 2]);
      expect(ids(FiltreInventaire.restants), [1]);
      expect(ids(FiltreInventaire.trouves), [2]);
      expect(ids(FiltreInventaire.tous, 'SF-0002'), [2]);
      expect(ids(FiltreInventaire.tous, 'vetements'), [1]);
      expect(ids(FiltreInventaire.tous, 'lampe maison'), [2]);
    });

    test('persistance JSON aller-retour et lecture tolérante', () {
      final session = SessionInventaire(
        trouves: {2, 1},
        debut: DateTime(2026, 12, 12, 9, 30),
        terminee: true,
      );
      final relu = decoderSessionInventaire(encoderSessionInventaire(session));
      expect(relu.trouves, {1, 2});
      expect(relu.debut, session.debut);
      expect(relu.terminee, isTrue);

      expect(decoderSessionInventaire(null).trouves, isEmpty);
      expect(decoderSessionInventaire('pas du json').trouves, isEmpty);
      final partiel = decoderSessionInventaire(
        '{"trouves":[1,"x",-2,3],"debut":"illisible","terminee":"oui"}',
      );
      expect(partiel.trouves, {1, 3});
      expect(partiel.debut, isNull);
      expect(partiel.terminee, isFalse);
    });
  });

  group('recherche globale (étape 21)', () {
    final articles = [_article(id: 1), _article(id: 2, nom: 'Lampe')];
    final ventes = [_vente(id: 3)];
    final depenses = [_depense(id: 1)];

    List<ResultatRecherche> chercher(String q) => chercherPartout(
      requete: q,
      articles: articles,
      ventes: ventes,
      depenses: depenses,
      plateformes: const ['Vinted', 'Leboncoin'],
    );

    test('requête vide = aucun résultat', () {
      expect(chercher(''), isEmpty);
      expect(chercher('   '), isEmpty);
    });

    test('articles par nom sans accents, catégorie et code SF', () {
      expect(
        chercher('veste').where((r) => r.type == TypeResultatRecherche.article),
        hasLength(1),
      );
      expect(
        chercher('vetements').map((r) => r.type),
        contains(TypeResultatRecherche.article),
      );
      final parCode = chercher('SF-0002');
      expect(parCode.first.route, '/stock/2/modifier');
    });

    test('ventes, dépenses, plateformes et aide groupées', () {
      final resultats = chercher('vinted');
      final groupes = grouperResultats(resultats);
      expect(
        groupes.map((g) => g.type),
        containsAll([
          TypeResultatRecherche.article,
          TypeResultatRecherche.vente,
          TypeResultatRecherche.plateforme,
        ]),
      );
      expect(chercher('cartons').single.route, '/depenses');
      expect(
        chercher('dac7').map((r) => r.type),
        contains(TypeResultatRecherche.aide),
      );
      expect(chercher('chaussures').single.route, '/ventes/recu/3');
    });

    test('tous les mots doivent correspondre', () {
      expect(chercher('veste introuvable'), isEmpty);
      expect(
        correspondRecherche('Brocante de Lille', 'brocante lille'),
        isTrue,
      );
      expect(correspondRecherche('Brocante', ''), isFalse);
    });

    test('requêtes récentes : plafond, doublons, tolérance', () {
      var recentes = <String>[];
      for (final q in [
        'a',
        'veste',
        'lampe',
        'Veste',
        'sf',
        'cartons',
        'aide',
        'prix',
      ]) {
        recentes = ajouterRequeteRecente(recentes, q);
      }
      expect(recentes, hasLength(nombreRecherchesRecentesMax));
      expect(recentes.first, 'prix');
      expect(recentes.where((r) => r.toLowerCase() == 'veste'), hasLength(1));
      final relu = decoderRecherchesRecentes(
        encoderRecherchesRecentes(recentes),
      );
      expect(relu, recentes);
      expect(decoderRecherchesRecentes('nimporte'), isEmpty);
      expect(decoderRecherchesRecentes('["ok", 3, ""]'), ['ok']);
    });
  });

  group('historique des prix (étape 21)', () {
    test('enregistre seulement les vrais changements, tri récent d’abord', () {
      var h = enregistrerChangementPrix(
        const {},
        articleId: 1,
        ancienPrix: null,
        nouveauPrix: 25,
        source: SourceChangementPrix.creation,
        date: DateTime(2026, 12, 1),
      );
      final meme = enregistrerChangementPrix(
        h,
        articleId: 1,
        ancienPrix: 25,
        nouveauPrix: 25.001,
        source: SourceChangementPrix.formulaire,
      );
      expect(identical(meme, h), isTrue);
      h = enregistrerChangementPrix(
        h,
        articleId: 1,
        ancienPrix: 25,
        nouveauPrix: 19.99,
        source: SourceChangementPrix.baisseDormant,
        date: DateTime(2026, 12, 10),
      );
      expect(h[1]!.map((c) => c.nouveauPrix), [19.99, 25]);
      expect(h[1]!.first.source, SourceChangementPrix.baisseDormant);
    });

    test('plafond d’entrées par article', () {
      var h = const <int, List<ChangementPrix>>{};
      for (var i = 0; i < nombreEntreesHistoriqueMax + 5; i++) {
        h = enregistrerChangementPrix(
          h,
          articleId: 1,
          ancienPrix: 100.0 + i,
          nouveauPrix: 99.0 + i,
          source: SourceChangementPrix.formulaire,
          date: DateTime(2026, 1, 1).add(Duration(days: i)),
        );
      }
      expect(h[1], hasLength(nombreEntreesHistoriqueMax));
    });

    test('variation totale et cas non calculables', () {
      final entrees = [
        ChangementPrix(
          date: DateTime(2026, 12, 10),
          ancienPrix: 25,
          nouveauPrix: 20,
          source: SourceChangementPrix.baisseDormant,
        ),
        ChangementPrix(
          date: DateTime(2026, 12, 1),
          ancienPrix: null,
          nouveauPrix: 25,
          source: SourceChangementPrix.creation,
        ),
      ];
      expect(variationTotalePourcent(entrees, 20), closeTo(-20, 0.001));
      expect(variationTotalePourcent(entrees, null), isNull);
      expect(variationTotalePourcent(const [], 20), isNull);
    });

    test('JSON aller-retour et lecture tolérante', () {
      final h = enregistrerChangementPrix(
        const {},
        articleId: 7,
        ancienPrix: 30,
        nouveauPrix: 24.99,
        source: SourceChangementPrix.prixPsychologique,
        date: DateTime(2026, 12, 12, 10),
      );
      final relu = decoderHistoriquePrix(encoderHistoriquePrix(h));
      expect(relu[7]!.single.nouveauPrix, 24.99);
      expect(relu[7]!.single.source, SourceChangementPrix.prixPsychologique);
      expect(decoderHistoriquePrix(null), isEmpty);
      expect(decoderHistoriquePrix('[]'), isEmpty);
      final partiel = decoderHistoriquePrix(
        '{"7":[{"date":"2026-12-12T10:00:00","ancien":30,"nouveau":25,'
        '"source":"inconnue"},{"date":"x"}],'
        '"abc":[],"8":"pas une liste"}',
      );
      expect(partiel.keys, [7]);
      expect(partiel[7]!.single.source, SourceChangementPrix.formulaire);
    });
  });
}
