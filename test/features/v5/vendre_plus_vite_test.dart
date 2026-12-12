import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/dashboard/domain/bilan_pro.dart';
import 'package:stockfripe/features/dashboard/domain/stats_avancees.dart';
import 'package:stockfripe/features/notifications/domain/notification_locale.dart';
import 'package:stockfripe/features/onboarding/domain/onboarding.dart';
import 'package:stockfripe/features/stock/domain/dormants.dart';
import 'package:stockfripe/features/stock/domain/filtres_stock.dart';

Article article({
  required int id,
  String nom = 'Article',
  String categorie = 'Divers',
  String plateforme = '',
  double prixAchat = 10,
  double? prixVenteVise,
  DateTime? dateAchat,
  String statut = 'en_vente',
}) {
  return Article(
    id: id,
    nom: '$nom $id',
    categorie: categorie,
    dateAchat: dateAchat ?? DateTime(2026, 12, 1),
    prixAchat: prixAchat,
    lieuAchat: '',
    statut: statut,
    prixVenteVise: prixVenteVise,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: plateforme,
    creeLe: DateTime(2026),
  );
}

VenteAvecArticle vente({
  required int id,
  required double prixReel,
  double prixAchat = 10,
  double fraisReels = 0,
  String categorie = 'Divers',
  String plateforme = 'Vinted',
  DateTime? dateVente,
  DateTime? dateAchat,
}) {
  final date = dateVente ?? DateTime(2026, 12, 10);
  return VenteAvecArticle(
    vente: Vente(
      id: id,
      articleId: id,
      prixReel: prixReel,
      dateVente: date,
      fraisReels: fraisReels,
      plateforme: plateforme,
    ),
    article: article(
      id: id,
      categorie: categorie,
      plateforme: plateforme,
      prixAchat: prixAchat,
      dateAchat: dateAchat ?? date.subtract(const Duration(days: 10)),
      statut: 'vendu',
    ),
  );
}

void main() {
  final maintenant = DateTime(2026, 12, 12, 10);

  group('onboarding (étape 14)', () {
    test('première ouverture avec prefs : affiché', () {
      expect(
        doitAfficherOnboarding(dejaVu: null, prefsDisponibles: true),
        isTrue,
      );
      expect(
        doitAfficherOnboarding(dejaVu: false, prefsDisponibles: true),
        isTrue,
      );
    });

    test('déjà vu : jamais réaffiché automatiquement', () {
      expect(
        doitAfficherOnboarding(dejaVu: true, prefsDisponibles: true),
        isFalse,
      );
    });

    test('sans prefs (tests) : jamais bloquant', () {
      expect(
        doitAfficherOnboarding(dejaVu: null, prefsDisponibles: false),
        isFalse,
      );
      expect(
        doitAfficherOnboarding(dejaVu: false, prefsDisponibles: false),
        isFalse,
      );
    });

    test('navigation bornée sur 3 écrans', () {
      expect(nombreEcransOnboarding, 3);
      expect(ecranSuivant(0), 1);
      expect(ecranSuivant(1), 2);
      expect(ecranSuivant(2), 2);
      expect(estDernierEcran(1), isFalse);
      expect(estDernierEcran(2), isTrue);
    });
  });

  group('filtres et tri stock (étape 14)', () {
    final articles = [
      article(
        id: 1,
        categorie: 'Vêtements',
        plateforme: 'Vinted',
        prixAchat: 8,
        prixVenteVise: 20,
        dateAchat: DateTime(2026, 11, 1),
      ),
      article(
        id: 2,
        categorie: 'Chaussures',
        plateforme: 'eBay',
        prixAchat: 30,
        prixVenteVise: 45,
        dateAchat: DateTime(2026, 12, 5),
      ),
      article(
        id: 3,
        categorie: 'vêtements',
        plateforme: 'Leboncoin',
        prixAchat: 5,
        prixVenteVise: 30,
        dateAchat: DateTime(2026, 10, 1),
      ),
    ];

    test('filtre catégorie insensible à la casse', () {
      final resultat = filtrerTrierArticles(
        articles,
        CriteresStock(categorie: 'Vêtements', maintenant: maintenant),
      );
      expect(resultat.map((a) => a.id), [1, 3]);
    });

    test('filtre plateforme', () {
      final resultat = filtrerTrierArticles(
        articles,
        CriteresStock(plateforme: 'ebay', maintenant: maintenant),
      );
      expect(resultat.map((a) => a.id), [2]);
    });

    test('dormants seulement, repost repousse', () {
      final sansRepost = filtrerTrierArticles(
        articles,
        CriteresStock(dormantsSeuls: true, maintenant: maintenant),
      );
      expect(sansRepost.map((a) => a.id), containsAll([1, 3]));
      expect(sansRepost.map((a) => a.id), isNot(contains(2)));

      final avecRepost = filtrerTrierArticles(
        articles,
        CriteresStock(
          dormantsSeuls: true,
          maintenant: maintenant,
          reposts: {1: DateTime(2026, 12, 10), 3: DateTime(2026, 12, 11)},
        ),
      );
      expect(avecRepost, isEmpty);
    });

    test('tri marge potentielle décroissante', () {
      final resultat = filtrerTrierArticles(
        articles,
        CriteresStock(
          tri: TriArticles.margePotentielle,
          maintenant: maintenant,
        ),
      );
      // Marges : 12, 15, 25 -> 3, 2, 1.
      expect(resultat.map((a) => a.id), [3, 2, 1]);
    });

    test('tri ancienneté : plus vieux d’abord', () {
      final resultat = filtrerTrierArticles(
        articles,
        CriteresStock(tri: TriArticles.anciennete, maintenant: maintenant),
      );
      expect(resultat.map((a) => a.id), [3, 1, 2]);
    });

    test('tri prix et date, liste d’origine intacte', () {
      final copie = List.of(articles);
      final parPrix = filtrerTrierArticles(
        articles,
        CriteresStock(tri: TriArticles.prixCroissant, maintenant: maintenant),
      );
      expect(parPrix.map((a) => a.id), [3, 1, 2]);
      expect(articles, copie);
    });

    test('valeurs disponibles dédupliquées et triées', () {
      expect(categoriesDisponibles(articles), ['Chaussures', 'Vêtements']);
      expect(plateformesDisponibles(articles), ['eBay', 'Leboncoin', 'Vinted']);
    });
  });

  group('dormants et repost (étape 14)', () {
    final vieux = article(
      id: 1,
      prixVenteVise: 40,
      dateAchat: DateTime(2026, 10, 1),
    );

    test('dormant sans repost, plus dormant après repost récent', () {
      expect(estDormant(vieux, maintenant, null), isTrue);
      expect(palierDormanceArticle(vieux, maintenant, null), 60);
      expect(estDormant(vieux, maintenant, DateTime(2026, 12, 10)), isFalse);
      // Repost ancien (> 30 j) : dormant à nouveau.
      expect(estDormant(vieux, maintenant, DateTime(2026, 11, 1)), isTrue);
    });

    test('repost antérieur à l’achat ignoré, vendu jamais dormant', () {
      expect(
        dateReferenceDormance(vieux, DateTime(2026, 9, 1)),
        vieux.dateAchat,
      );
      final vendu = article(
        id: 2,
        dateAchat: DateTime(2026, 1, 1),
        statut: 'vendu',
      );
      expect(estDormant(vendu, maintenant, null), isFalse);
    });

    test('badge repost récent', () {
      expect(repostRecent(DateTime(2026, 12, 10), maintenant), isTrue);
      expect(repostRecent(DateTime(2026, 11, 1), maintenant), isFalse);
      expect(repostRecent(null, maintenant), isFalse);
    });

    test('baisse suggérée selon palier, bornée par le plancher', () {
      // 72 jours -> palier 60 -> -15 % : 40 -> 34.
      expect(prixApresBaisseDormant(vieux, maintenant, null), 34);
      expect(
        prixApresBaisseDormant(
          vieux,
          maintenant,
          null,
          prixPlancherArticle: 36,
        ),
        36,
      );
      // Pas dormant -> pas de baisse.
      final recent = article(id: 3, prixVenteVise: 40);
      expect(prixApresBaisseDormant(recent, maintenant, null), isNull);
    });

    test('stockDormant tient compte des reposts', () {
      final resume = stockDormant(
        [vieux],
        maintenant,
        reposts: {1: DateTime(2026, 12, 10)},
      );
      expect(resume.articles, isEmpty);
      expect(resume.capitalImmobilise, 0);
    });

    test('notification dormance repoussée par le repost', () {
      final notifs = genererNotifications(
        articles: [
          ArticleNotif(
            nom: 'Veste',
            dateAchat: DateTime(2026, 10, 1),
            dateReference: DateTime(2026, 12, 10),
            prixAchat: 10,
            vendu: false,
          ),
        ],
        ventes: const [],
        objectifMensuel: 0,
        beneficeMois: 0,
        maintenant: maintenant,
        reglages: reglagesNotificationsDefaut(),
      );
      expect(
        notifs.where((n) => n.type == TypeNotification.stockDormant),
        isEmpty,
      );
    });

    test('JSON reposts aller-retour et lecture tolérante', () {
      final reposts = {1: DateTime(2026, 12, 10, 9), 7: DateTime(2026, 11, 2)};
      expect(decoderReposts(encoderReposts(reposts)), reposts);
      expect(decoderReposts(null), isEmpty);
      expect(decoderReposts('pas du json'), isEmpty);
      expect(decoderReposts('{"x":"2026-12-01","2":"nimporte"}'), isEmpty);
    });
  });

  group('statistiques avancées (étape 14)', () {
    test('état vide propre', () {
      final s = calculerStatsAvancees(const [], const []);
      expect(s.aDesVentes, isFalse);
      expect(s.tauxRotation, 0);
      expect(s.delaiMoyenJours, isNull);
      expect(s.margeMoyenneParVente, isNull);
      expect(s.topCategories, isEmpty);
      expect(s.meilleurMois, isNull);
    });

    test('rotation, délai et marge moyenne', () {
      final ventes = [
        vente(id: 1, prixReel: 30, prixAchat: 10),
        vente(id: 2, prixReel: 20, prixAchat: 10, fraisReels: 2),
      ];
      final articles = [
        ...ventes.map((v) => v.article),
        article(id: 3),
        article(id: 4),
      ];
      final s = calculerStatsAvancees(ventes, articles);
      expect(s.tauxRotation, 0.5);
      expect(s.delaiMoyenJours, 10);
      // Marges 20 et 8 -> moyenne 14.
      expect(s.margeMoyenneParVente, 14);
    });

    test('top catégories et plateformes, meilleur mois', () {
      final ventes = [
        vente(
          id: 1,
          prixReel: 50,
          categorie: 'Vêtements',
          plateforme: 'Vinted',
          dateVente: DateTime(2026, 11, 15),
        ),
        vente(
          id: 2,
          prixReel: 30,
          categorie: 'Chaussures',
          plateforme: 'eBay',
          dateVente: DateTime(2026, 12, 5),
        ),
        vente(
          id: 3,
          prixReel: 25,
          categorie: 'Vêtements',
          plateforme: 'Vinted',
          dateVente: DateTime(2026, 11, 20),
        ),
      ];
      final s = calculerStatsAvancees(
        ventes,
        ventes.map((v) => v.article).toList(),
      );
      expect(s.topCategories.first.nom, 'Vêtements');
      expect(s.topCategories.first.benefice, 55);
      expect(s.topCategories.first.nombreVentes, 2);
      expect(s.topPlateformes.first.nom, 'Vinted');
      expect(s.meilleurMois?.annee, 2026);
      expect(s.meilleurMois?.mois, 11);
      expect(s.meilleurMois?.montant, 55);
      expect(s.tauxRotation, 1);
    });
  });
}
