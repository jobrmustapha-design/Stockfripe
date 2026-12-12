import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/caisse/domain/caisse.dart';
import 'package:stockfripe/features/compte/domain/articles_boutique.dart';
import 'package:stockfripe/features/compte/domain/boutiques.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';
import 'package:stockfripe/features/notifications/domain/notification_locale.dart';
import 'package:stockfripe/features/stock/domain/rappels_repost.dart';

Article _article({
  required int id,
  String nom = 'Veste en jean',
  String categorie = 'Vêtements',
  String statut = 'en_vente',
  double prixAchat = 10,
  double? prixVenteVise = 40,
}) => Article(
  id: id,
  nom: nom,
  categorie: categorie,
  dateAchat: DateTime(2026, 11, 1),
  prixAchat: prixAchat,
  lieuAchat: 'Brocante de Lille',
  statut: statut,
  prixVenteVise: prixVenteVise,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: '',
  creeLe: DateTime(2026, 11, 1),
);

void main() {
  final maintenant = DateTime(2026, 12, 12, 15, 30);

  group('Caisse : panier (V15)', () {
    test('ajout, dédup pièce unique, article vendu refusé, retrait', () {
      var panier = ajouterAuPanier(const [], _article(id: 1));
      expect(panier.single.prixNegocie, 40);
      expect(panier.single.code, 'SF-0001');
      // Déjà au panier : inchangé.
      panier = ajouterAuPanier(panier, _article(id: 1));
      expect(panier.length, 1);
      // Vendu : refusé.
      panier = ajouterAuPanier(panier, _article(id: 2, statut: 'vendu'));
      expect(panier.length, 1);
      // Sans prix visé : départ au prix d'achat.
      panier = ajouterAuPanier(
        panier,
        _article(id: 3, prixAchat: 7.5, prixVenteVise: null),
      );
      expect(panier.last.prixNegocie, 7.5);
      panier = retirerDuPanier(panier, 1);
      expect(panier.map((l) => l.articleId), [3]);
    });

    test('prix négocié borné ≥ 0 et arrondi au centime', () {
      var panier = ajouterAuPanier(const [], _article(id: 1));
      panier = modifierPrixPanier(panier, 1, 33.333);
      expect(panier.single.prixNegocie, 33.33);
      panier = modifierPrixPanier(panier, 1, -5);
      expect(panier.single.prixNegocie, 0);
    });

    test('recherche caisse : nom sans accents, catégorie, code SF', () {
      final articles = [
        _article(id: 1, nom: 'Veste en jean'),
        _article(id: 2, nom: 'Écharpe rouge', categorie: 'Accessoires'),
        _article(id: 3, nom: 'Vendu', statut: 'vendu'),
      ];
      expect(articlesCaisseDisponibles(articles, '').length, 2);
      expect(articlesCaisseDisponibles(articles, 'echarpe').single.id, 2);
      expect(articlesCaisseDisponibles(articles, 'accessoires').single.id, 2);
      expect(articlesCaisseDisponibles(articles, 'SF-0001').single.id, 1);
      expect(articlesCaisseDisponibles(articles, 'sf 2').single.id, 2);
      expect(articlesCaisseDisponibles(articles, 'introuvable'), isEmpty);
    });
  });

  group('Caisse : remise, total, monnaie (V15)', () {
    final panier = [
      const LignePanier(
        articleId: 1,
        nom: 'A',
        prixInitial: 40,
        prixNegocie: 40,
      ),
      const LignePanier(
        articleId: 2,
        nom: 'B',
        prixInitial: 10,
        prixNegocie: 10,
      ),
    ];

    test('remise % et €, bornée au sous-total', () {
      expect(sousTotalPanier(panier), 50);
      expect(montantRemise(50, const RemiseCaisse.pourcent(10)), 5);
      expect(totalPanier(panier, const RemiseCaisse.pourcent(10)), 45);
      expect(montantRemise(50, const RemiseCaisse.euros(7.5)), 7.5);
      expect(totalPanier(panier, const RemiseCaisse.euros(7.5)), 42.5);
      // Bornes : jamais plus que le sous-total, jamais négatif.
      expect(montantRemise(50, const RemiseCaisse.euros(999)), 50);
      expect(montantRemise(50, const RemiseCaisse.pourcent(150)), 50);
      expect(montantRemise(50, const RemiseCaisse.pourcent(-10)), 0);
      expect(totalPanier(panier, const RemiseCaisse.aucune()), 50);
      expect(const RemiseCaisse.pourcent(10).libelle, '-10 %');
    });

    test('monnaie à rendre et manque', () {
      expect(monnaieARendre(42.5, 50), 7.5);
      expect(monnaieARendre(42.5, 42.5), 0);
      expect(monnaieARendre(42.5, 40), isNull);
      expect(manqueAEncaisser(42.5, 40), 2.5);
      expect(manqueAEncaisser(42.5, 50), 0);
    });

    test('répartition de la remise : somme exacte au centime', () {
      // 3 lignes de 10 €, remise 10 % : 9 € chacune.
      final trois = [
        for (var i = 1; i <= 3; i++)
          LignePanier(
            articleId: i,
            nom: 'A$i',
            prixInitial: 10,
            prixNegocie: 10,
          ),
      ];
      final finaux = repartirRemise(trois, const RemiseCaisse.pourcent(10));
      expect(finaux, [9, 9, 9]);

      // Cas tordu : 10 + 10 + 10, remise 1 € -> total 29,00 exact.
      final tordus = repartirRemise(trois, const RemiseCaisse.euros(1));
      expect(tordus.fold<double>(0, (t, p) => t + p), closeTo(29, 0.001));
      expect(tordus, [9.67, 9.67, 9.66]);

      // Prorata : 40 + 10, remise 10 % -> 36 + 9.
      expect(repartirRemise(panier, const RemiseCaisse.pourcent(10)), [36, 9]);
      // Ligne à 0 € : reste à 0, l'autre absorbe tout.
      final avecZero = [
        const LignePanier(
          articleId: 1,
          nom: 'Offert',
          prixInitial: 0,
          prixNegocie: 0,
        ),
        const LignePanier(
          articleId: 2,
          nom: 'B',
          prixInitial: 20,
          prixNegocie: 20,
        ),
      ];
      expect(repartirRemise(avecZero, const RemiseCaisse.euros(5)), [0, 15]);
      expect(repartirRemise(const [], const RemiseCaisse.euros(5)), isEmpty);
    });

    test('reçu global : boutique, lignes, remise, paiement, mention', () {
      final texte = texteRecuCaisse(
        boutique: 'Fripe de Léa',
        panier: panier,
        remise: const RemiseCaisse.pourcent(10),
        paiement: ModePaiementCaisse.especes,
        date: maintenant,
        recu: 50,
      );
      expect(texte, contains('Fripe de Léa'));
      expect(texte, contains('N° CAI-20261212-153000'));
      expect(texte, contains('A (SF-0001) : 36,00 €'));
      expect(texte, contains('Sous-total : 50,00 €'));
      expect(texte, contains('Remise -10 % : -5,00 €'));
      expect(texte, contains('Total : 45,00 €'));
      expect(texte, contains('Paiement : Espèces'));
      expect(texte, contains('Reçu : 50,00 €'));
      expect(texte, contains('Monnaie rendue : 5,00 €'));
      expect(texte, contains('Vente entre particuliers — TVA non applicable'));
      // Aucun prix d'achat ni marge côté acheteur.
      expect(texte, isNot(contains('prix d’achat')));
      expect(texte.toLowerCase(), isNot(contains('marge')));
    });
  });

  group('Articles par boutique (V15)', () {
    final boutiques = EtatBoutiques(
      boutiques: const [
        ProfilBoutique(id: 'principale', nom: 'Fripe de Léa'),
        ProfilBoutique(id: 'b2', nom: 'Stand marché'),
      ],
      idActive: 'principale',
    );

    test('rattacher, détacher, boutique supprimée = sans boutique', () {
      var mapping = rattacherArticle(const {}, articleId: 1, boutiqueId: 'b2');
      expect(boutiqueDeArticle(mapping, 1, boutiques), 'b2');
      mapping = rattacherArticle(mapping, articleId: 1, boutiqueId: null);
      expect(boutiqueDeArticle(mapping, 1, boutiques), isNull);
      // Boutique disparue depuis : traité comme non rattaché.
      expect(boutiqueDeArticle(const {1: 'disparue'}, 1, boutiques), isNull);
    });

    test('filtre stock par boutique et sans boutique', () {
      final articles = [_article(id: 1), _article(id: 2), _article(id: 3)];
      const mapping = {1: 'principale', 2: 'b2'};
      expect(
        filtrerArticlesParBoutique(articles, mapping, boutiques, null).length,
        3,
      );
      expect(
        filtrerArticlesParBoutique(
          articles,
          mapping,
          boutiques,
          'b2',
        ).single.id,
        2,
      );
      expect(
        filtrerArticlesParBoutique(
          articles,
          mapping,
          boutiques,
          filtreSansBoutique,
        ).single.id,
        3,
      );
    });

    test('stats par boutique : articles, ventes, bénéfice', () {
      final articles = [
        _article(id: 1, prixAchat: 10),
        _article(id: 2, prixAchat: 5, statut: 'vendu'),
        _article(id: 3, prixAchat: 8),
      ];
      final ventes = [
        VenteAvecArticle(
          vente: Vente(
            id: 1,
            articleId: 2,
            prixReel: 25,
            dateVente: DateTime(2026, 12, 1),
            fraisReels: 2,
            plateforme: 'Autre / en main propre',
          ),
          article: articles[1],
        ),
      ];
      final stats = statsParBoutique(
        articles: articles,
        ventes: ventes,
        mapping: const {1: 'principale', 2: 'principale'},
        boutiques: boutiques,
      );
      expect(stats.length, 3); // 2 boutiques + sans boutique
      expect(stats[0].nom, 'Fripe de Léa');
      expect(stats[0].articles, 2);
      expect(stats[0].actifs, 1);
      expect(stats[0].ventes, 1);
      expect(stats[0].benefice, 18); // 25 - 5 - 2
      expect(stats[1].articles, 0);
      expect(stats[2].nom, 'Sans boutique');
      expect(stats[2].articles, 1);
    });

    test('mapping JSON tolérant + sauvegarde liste blanche', () {
      const mapping = {1: 'principale', 2: 'b2'};
      expect(decoderArticlesBoutique(encoderArticlesBoutique(mapping)), {
        1: 'principale',
        2: 'b2',
      });
      expect(decoderArticlesBoutique('n’importe quoi'), isEmpty);
      expect(decoderArticlesBoutique('{"x":"b2","3":42,"4":""}'), isEmpty);
      expect(clesEtatLocalSauvegarde, contains(cleArticlesBoutique));
      expect(clesEtatLocalSauvegarde, contains(cleRappelsRepost));
    });
  });

  group('Rappels de repost planifiés (V15)', () {
    test('échéances proposées et libellés', () {
      expect(echeanceDansJours(maintenant, 1), DateTime(2026, 12, 13));
      expect(echeanceDansJours(maintenant, 3), DateTime(2026, 12, 15));
      expect(echeanceDansJours(maintenant, 7), DateTime(2026, 12, 19));
      expect(libelleEcheanceRappel(maintenant, maintenant), 'aujourd’hui');
      expect(
        libelleEcheanceRappel(DateTime(2026, 12, 13), maintenant),
        'demain',
      );
      expect(
        libelleEcheanceRappel(DateTime(2026, 12, 10), maintenant),
        'en retard de 2 j',
      );
      expect(
        libelleEcheanceRappel(DateTime(2026, 12, 19), maintenant),
        'dans 7 j',
      );
    });

    test('planifier déduplique par article, tri par échéance', () {
      var rappels = planifierRappel(
        const [],
        articleId: 2,
        echeance: DateTime(2026, 12, 19),
      );
      rappels = planifierRappel(
        rappels,
        articleId: 1,
        echeance: DateTime(2026, 12, 13),
      );
      expect(rappels.map((r) => r.articleId), [1, 2]);
      // Replanifier remplace, pas de doublon.
      rappels = planifierRappel(
        rappels,
        articleId: 1,
        echeance: DateTime(2026, 12, 25),
      );
      expect(rappels.length, 2);
      expect(rappelDeArticle(rappels, 1)!.echeance, DateTime(2026, 12, 25));
      rappels = effacerRappel(rappels, 1);
      expect(rappels.single.articleId, 2);
    });

    test('échus vs à venir, JSON tolérant', () {
      final rappels = [
        RappelRepost(articleId: 1, echeance: DateTime(2026, 12, 12)),
        RappelRepost(articleId: 2, echeance: DateTime(2026, 12, 20)),
        RappelRepost(articleId: 3, echeance: DateTime(2026, 12, 1)),
      ];
      expect(rappelsEchus(rappels, maintenant).map((r) => r.articleId), [3, 1]);
      expect(rappelsAVenir(rappels, maintenant).single.articleId, 2);

      final relus = decoderRappelsRepost(encoderRappelsRepost(rappels));
      expect(relus.map((r) => r.articleId), [3, 1, 2]);
      expect(decoderRappelsRepost('pas du json'), isEmpty);
      expect(decoderRappelsRepost('[{"articleId":"x"}]'), isEmpty);
      // Doublons dans le fichier : dernière échéance gagne.
      final doublons = decoderRappelsRepost(
        '[{"articleId":1,"echeance":"2026-12-13"},'
        '{"articleId":1,"echeance":"2026-12-20"}]',
      );
      expect(doublons.single.echeance, DateTime(2026, 12, 20));
    });

    test('notification quand échu, pas avant, pas si vendu', () {
      List<NotificationLocale> generer({required bool vendu}) =>
          genererNotifications(
            articles: [
              ArticleNotif(
                id: 1,
                nom: 'Veste en jean',
                dateAchat: DateTime(2026, 11, 1),
                prixAchat: 10,
                vendu: vendu,
              ),
            ],
            ventes: const [],
            objectifMensuel: 0,
            beneficeMois: 0,
            maintenant: maintenant,
            reglages: reglagesNotificationsDefaut(),
            rappelsRepost: [
              RappelRepost(articleId: 1, echeance: DateTime(2026, 12, 12)),
              RappelRepost(articleId: 1, echeance: DateTime(2026, 12, 12)),
            ],
          ).where((n) => n.type == TypeNotification.repostPlanifie).toList();

      final echues = generer(vendu: false);
      // Déduplication par clé malgré le doublon d'entrée.
      expect(echues.length, 1);
      expect(echues.single.titre, contains('Veste en jean'));
      expect(echues.single.route, '/stock');
      expect(generer(vendu: true), isEmpty);

      // Échéance future : aucune notification.
      final futures = genererNotifications(
        articles: [
          ArticleNotif(
            id: 1,
            nom: 'Veste en jean',
            dateAchat: DateTime(2026, 11, 1),
            prixAchat: 10,
            vendu: false,
          ),
        ],
        ventes: const [],
        objectifMensuel: 0,
        beneficeMois: 0,
        maintenant: maintenant,
        reglages: reglagesNotificationsDefaut(),
        rappelsRepost: [
          RappelRepost(articleId: 1, echeance: DateTime(2026, 12, 19)),
        ],
      ).where((n) => n.type == TypeNotification.repostPlanifie);
      expect(futures, isEmpty);
    });
  });
}
