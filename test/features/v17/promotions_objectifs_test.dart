import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/core/theme/couleur_accent.dart';
import 'package:stockfripe/features/annonces/domain/generateur_annonce.dart';
import 'package:stockfripe/features/compte/domain/boutiques.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';
import 'package:stockfripe/features/promotions/domain/campagnes_soldes.dart';
import 'package:stockfripe/features/promotions/domain/objectifs_boutique.dart';
import 'package:stockfripe/features/stock/domain/selection_stock.dart';

Article _article({required int id, String statut = 'en_vente'}) => Article(
  id: id,
  nom: 'Article $id',
  categorie: 'Vêtements',
  dateAchat: DateTime(2026, 11, 1),
  prixAchat: 10,
  lieuAchat: '',
  statut: statut,
  prixVenteVise: 40,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: '',
  creeLe: DateTime(2026, 11, 1),
);

CampagneSoldes _campagne({
  String id = 'c1',
  int pourcentage = 20,
  DateTime? debut,
  DateTime? fin,
  List<int> articleIds = const [1, 2],
  DateTime? creeLe,
}) => CampagneSoldes(
  id: id,
  nom: 'Soldes d’hiver',
  pourcentage: pourcentage,
  dateDebut: debut ?? DateTime(2026, 12, 10),
  dateFin: fin ?? DateTime(2026, 12, 20),
  articleIds: articleIds,
  creeLe: creeLe ?? DateTime(2026, 12, 9),
);

VenteAvecArticle _vente(
  Article article, {
  required double prixReel,
  double frais = 0,
  required DateTime dateVente,
}) => VenteAvecArticle(
  vente: Vente(
    id: article.id,
    articleId: article.id,
    prixReel: prixReel,
    dateVente: dateVente,
    fraisReels: frais,
    plateforme: 'Vinted',
  ),
  article: article,
);

void main() {
  group('Campagnes soldes (V17)', () {
    test('prix promo arrondi au centime, borné, jamais négatif', () {
      expect(prixPromo(40, 20), 32);
      expect(prixPromo(19.99, 30), 13.99);
      expect(prixPromo(10, 0), 10);
      expect(prixPromo(10, 100), 0);
      expect(prixPromo(10, 150), 0);
      expect(prixPromo(10, -20), 10);
    });

    test('fenêtre de dates : bornes incluses, avant/après', () {
      final campagne = _campagne();
      expect(
        statutCampagne(campagne, DateTime(2026, 12, 9, 23)),
        StatutCampagne.aVenir,
      );
      expect(
        statutCampagne(campagne, DateTime(2026, 12, 10)),
        StatutCampagne.active,
      );
      expect(
        statutCampagne(campagne, DateTime(2026, 12, 20, 23, 59)),
        StatutCampagne.active,
      );
      expect(
        statutCampagne(campagne, DateTime(2026, 12, 21)),
        StatutCampagne.terminee,
      );
    });

    test('chevauchement : la plus récemment créée gagne', () {
      final ancienne = _campagne(
        id: 'c1',
        pourcentage: 10,
        creeLe: DateTime(2026, 12, 1),
      );
      final recente = _campagne(
        id: 'c2',
        pourcentage: 30,
        articleIds: const [1],
        creeLe: DateTime(2026, 12, 5),
      );
      final maintenant = DateTime(2026, 12, 12);
      expect(campagnePourArticle([ancienne, recente], 1, maintenant)?.id, 'c2');
      // Article 2 seulement dans l'ancienne.
      expect(campagnePourArticle([ancienne, recente], 2, maintenant)?.id, 'c1');
      // Hors fenêtre ou article absent : aucune campagne.
      expect(
        campagnePourArticle([ancienne, recente], 1, DateTime(2027, 1, 1)),
        isNull,
      );
      expect(campagnePourArticle([ancienne], 99, maintenant), isNull);
      expect(prixPromoArticle([ancienne, recente], 1, 40, maintenant), 28);
      expect(prixPromoArticle([ancienne], 1, null, maintenant), isNull);
      expect(prixPromoArticle([ancienne], 1, 0, maintenant), isNull);
    });

    test('validation : nom, remise, dates, sélection', () {
      String? valider({
        String nom = 'Soldes',
        int? pourcentage = 20,
        DateTime? debut,
        DateTime? fin,
        Iterable<int> ids = const [1],
      }) => validerCampagne(
        nom: nom,
        pourcentage: pourcentage,
        dateDebut: debut ?? DateTime(2026, 12, 10),
        dateFin: fin ?? DateTime(2026, 12, 20),
        articleIds: ids,
      );
      expect(valider(), isNull);
      expect(valider(nom: '  '), isNotNull);
      expect(valider(pourcentage: null), isNotNull);
      expect(valider(pourcentage: 0), isNotNull);
      expect(valider(pourcentage: 91), isNotNull);
      expect(valider(fin: DateTime(2026, 12, 9)), isNotNull);
      expect(valider(ids: const []), isNotNull);
      // Même jour début/fin : valide.
      expect(valider(fin: DateTime(2026, 12, 10)), isNull);
    });

    test('ajout déduplique les ids, suppression, tri par statut', () {
      var campagnes = ajouterCampagne(
        const [],
        _campagne(articleIds: const [1, 1, 2, 0]),
      );
      expect(campagnes.single.articleIds, [1, 2]);
      campagnes = ajouterCampagne(
        campagnes,
        _campagne(
          id: 'future',
          debut: DateTime(2027, 1, 1),
          fin: DateTime(2027, 1, 10),
        ),
      );
      campagnes = ajouterCampagne(
        campagnes,
        _campagne(
          id: 'passee',
          debut: DateTime(2026, 11, 1),
          fin: DateTime(2026, 11, 10),
        ),
      );
      final triees = trierCampagnes(campagnes, DateTime(2026, 12, 12));
      expect(triees.map((c) => c.id), ['c1', 'future', 'passee']);
      expect(supprimerCampagne(campagnes, 'c1').length, 2);
      expect(supprimerCampagne(campagnes, 'inconnue').length, 3);
    });

    test('JSON tolérant : doublons et entrées illisibles écartés', () {
      final campagnes = decoderCampagnes(
        encoderCampagnes([_campagne(), _campagne(id: 'c2')]),
      );
      expect(campagnes.length, 2);
      expect(campagnes.first.pourcentage, 20);
      expect(decoderCampagnes(null), isEmpty);
      expect(decoderCampagnes('pas du json'), isEmpty);
      expect(decoderCampagnes('{"a":1}'), isEmpty);
      final relues = decoderCampagnes(
        '[{"id":"x","nom":"S","pourcentage":20,'
        '"dateDebut":"2026-12-10","dateFin":"2026-12-20",'
        '"articleIds":[1,"a",1,-3]},'
        '{"id":"x","nom":"Doublon","pourcentage":10,'
        '"dateDebut":"2026-12-10","dateFin":"2026-12-20"},'
        '{"id":"y","nom":"","pourcentage":10,'
        '"dateDebut":"2026-12-10","dateFin":"2026-12-20"},'
        '{"id":"z","nom":"Trop","pourcentage":99,'
        '"dateDebut":"2026-12-10","dateFin":"2026-12-20"}]',
      );
      expect(relues.single.id, 'x');
      expect(relues.single.articleIds, [1]);
    });

    test('annonce promo : prix promo, mention soldes, hashtag', () {
      final annonce = genererAnnonce(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        plateforme: 'Vinted',
        etat: EtatArticle.tresBonEtat,
        ton: TonAnnonce.vendeur,
        prixVise: 40,
        prixPromo: 32,
        pourcentagePromo: 20,
        nomCampagne: 'Soldes d’hiver',
        dateFinPromo: DateTime(2026, 12, 20),
      );
      expect(annonce.description, contains('Prix promo : 32,00 €'));
      expect(
        annonce.description,
        contains(
          'Soldes « Soldes d’hiver » : -20 % jusqu’au 20/12/2026 '
          '(au lieu de 40,00 €)',
        ),
      );
      expect(annonce.hashtags, contains('soldes'));
      expect(annonce.hashtags.length, lessThanOrEqualTo(8));
      // Sans campagne : texte historique, aucun hashtag soldes.
      final sansPromo = genererAnnonce(
        nom: 'Veste en jean',
        categorie: 'Vêtements',
        plateforme: 'Vinted',
        etat: EtatArticle.tresBonEtat,
        ton: TonAnnonce.vendeur,
        prixVise: 40,
      );
      expect(sansPromo.description, contains('Prix : 40,00 €'));
      expect(sansPromo.description, isNot(contains('Soldes')));
      expect(sansPromo.hashtags, isNot(contains('soldes')));
    });
  });

  group('Objectifs par boutique (V17)', () {
    final boutiques = EtatBoutiques(
      boutiques: const [
        ProfilBoutique(id: 'principale', nom: 'Principale'),
        ProfilBoutique(id: 'seconde', nom: 'Seconde'),
      ],
      idActive: 'principale',
    );
    final maintenant = DateTime(2026, 12, 12);

    test('bénéfice du mois : boutique et mois filtrés', () {
      final ventes = [
        // Principale, décembre : 40 - 10 - 2 = 28.
        _vente(_article(id: 1), prixReel: 40, frais: 2, dateVente: maintenant),
        // Principale, novembre : hors mois.
        _vente(
          _article(id: 2),
          prixReel: 50,
          dateVente: DateTime(2026, 11, 20),
        ),
        // Seconde, décembre.
        _vente(_article(id: 3), prixReel: 30, dateVente: maintenant),
        // Sans boutique, décembre.
        _vente(_article(id: 4), prixReel: 90, dateVente: maintenant),
      ];
      const mapping = {1: 'principale', 2: 'principale', 3: 'seconde'};
      expect(
        beneficeMoisBoutique(
          ventes: ventes,
          mapping: mapping,
          boutiques: boutiques,
          boutiqueId: 'principale',
          maintenant: maintenant,
        ),
        28,
      );
      expect(
        beneficeMoisBoutique(
          ventes: ventes,
          mapping: mapping,
          boutiques: boutiques,
          boutiqueId: 'seconde',
          maintenant: maintenant,
        ),
        20,
      );
    });

    test('progression : ratio borné, atteint, reste, sans objectif', () {
      final ventes = [
        _vente(_article(id: 1), prixReel: 60, dateVente: maintenant),
      ];
      const mapping = {1: 'principale'};
      final progression = progressionObjectifBoutique(
        objectifs: const {'principale': 100},
        boutiqueId: 'principale',
        ventes: ventes,
        mapping: mapping,
        boutiques: boutiques,
        maintenant: maintenant,
      )!;
      expect(progression.realise, 50);
      expect(progression.ratio, 0.5);
      expect(progression.pourcentage, 50);
      expect(progression.atteint, isFalse);
      expect(progression.reste, 50);

      final depasse = ProgressionObjectifBoutique(realise: 150, objectif: 100);
      expect(depasse.ratio, 1);
      expect(depasse.pourcentage, 150);
      expect(depasse.atteint, isTrue);
      expect(depasse.reste, 0);

      final negatif = ProgressionObjectifBoutique(realise: -20, objectif: 100);
      expect(negatif.ratio, 0);
      expect(negatif.reste, 120);

      expect(
        progressionObjectifBoutique(
          objectifs: const {},
          boutiqueId: 'principale',
          ventes: ventes,
          mapping: mapping,
          boutiques: boutiques,
          maintenant: maintenant,
        ),
        isNull,
      );
    });

    test('définir/retirer et JSON tolérant', () {
      var objectifs = definirObjectifBoutique(
        const {},
        boutiqueId: 'principale',
        objectif: 499.999,
      );
      expect(objectifs['principale'], 500);
      objectifs = definirObjectifBoutique(
        objectifs,
        boutiqueId: 'principale',
        objectif: 0,
      );
      expect(objectifs, isEmpty);
      expect(decoderObjectifsBoutique(encoderObjectifsBoutique({'a': 300})), {
        'a': 300.0,
      });
      expect(decoderObjectifsBoutique(null), isEmpty);
      expect(decoderObjectifsBoutique('[]'), isEmpty);
      expect(decoderObjectifsBoutique('{"a":300,"b":0,"c":"x","":50}'), {
        'a': 300.0,
      });
    });
  });

  group('Finitions V17', () {
    test('tout cocher / tout décocher les visibles seulement', () {
      final visibles = [_article(id: 1), _article(id: 2), _article(id: 3)];
      expect(toutCocherOuDecocher(const {}, visibles), {1, 2, 3});
      expect(toutCocherOuDecocher(const {1}, visibles), {1, 2, 3});
      expect(toutCocherOuDecocher(const {1, 2, 3}, visibles), isEmpty);
      expect(toutCocherOuDecocher(const {9}, const []), isEmpty);
    });

    test('8 nuances, anciennes valeurs toujours lues', () {
      expect(NuanceBleue.values.length, 8);
      expect(NuanceBleue.values.map((n) => n.libelle).toSet().length, 8);
      // Persistance compatible : les 4 noms historiques inchangés.
      expect(NuanceBleue.depuisNom('royal'), NuanceBleue.royal);
      expect(NuanceBleue.depuisNom('cyan'), NuanceBleue.cyan);
      expect(NuanceBleue.depuisNom('nuit'), NuanceBleue.nuit);
      expect(NuanceBleue.depuisNom('indigo'), NuanceBleue.indigo);
      expect(NuanceBleue.depuisNom('turquoise'), NuanceBleue.turquoise);
      expect(NuanceBleue.depuisNom('violet'), NuanceBleue.violet);
      expect(NuanceBleue.depuisNom('inconnue'), NuanceBleue.royal);
    });

    test('campagnes et objectifs dans la sauvegarde complète', () {
      expect(clesEtatLocalSauvegarde, contains(cleCampagnesSoldes));
      expect(clesEtatLocalSauvegarde, contains(cleObjectifsBoutique));
    });
  });
}
