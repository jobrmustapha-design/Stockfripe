import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/accomplissements/domain/nouveautes.dart';
import 'package:stockfripe/features/accomplissements/domain/recap_hebdo.dart';
import 'package:stockfripe/features/accomplissements/domain/trophees.dart';
import 'package:stockfripe/features/caisse/domain/caisse.dart';
import 'package:stockfripe/features/contacts/domain/contacts.dart';
import 'package:stockfripe/features/notifications/domain/notification_locale.dart';
import 'package:stockfripe/features/promotions/domain/campagnes_soldes.dart';
import 'package:stockfripe/features/reglages/domain/export_csv.dart';
import 'package:stockfripe/features/stock/domain/plan_baisses.dart';

Article _article({
  required int id,
  String statut = 'en_vente',
  String lieuAchat = '',
  DateTime? dateAchat,
  DateTime? creeLe,
  double prixAchat = 10,
  double? prixVenteVise = 40,
}) => Article(
  id: id,
  nom: 'Article $id',
  categorie: 'Vêtements',
  dateAchat: dateAchat ?? DateTime(2026, 11, 1),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: statut,
  prixVenteVise: prixVenteVise,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: '',
  creeLe: creeLe ?? DateTime(2026, 11, 1),
);

VenteAvecArticle _vente(
  Article article, {
  required double prixReel,
  required DateTime dateVente,
}) => VenteAvecArticle(
  vente: Vente(
    id: article.id,
    articleId: article.id,
    prixReel: prixReel,
    dateVente: dateVente,
    fraisReels: 0,
    plateforme: 'Vinted',
  ),
  article: article,
);

CampagneSoldes _campagne({
  String id = 'c1',
  int pourcentage = 20,
  DateTime? debut,
  DateTime? fin,
  List<int> articleIds = const [1],
}) => CampagneSoldes(
  id: id,
  nom: 'Soldes d’hiver',
  pourcentage: pourcentage,
  dateDebut: debut ?? DateTime(2026, 12, 10),
  dateFin: fin ?? DateTime(2026, 12, 20),
  articleIds: articleIds,
  creeLe: DateTime(2026, 12, 9),
);

Trophee _parId(List<Trophee> trophees, String id) =>
    trophees.firstWhere((t) => t.id == id);

void main() {
  group('Trophées (V18)', () {
    test('aucune donnée : aucun faux déblocage, progressions à 0', () {
      final trophees = calculerTrophees(
        articles: const [],
        ventes: const [],
        campagnesCreees: 0,
        objectifMensuel: 0,
      );
      expect(tropheesDebloques(trophees), isEmpty);
      expect(trophees.every((t) => t.progression == 0), isTrue);
      expect(prochainTrophee(trophees), isNotNull);
    });

    test('ventes et bénéfice : seuils exacts, progression bornée', () {
      final articles = [for (var i = 1; i <= 10; i++) _article(id: i)];
      final ventes = [
        for (final a in articles)
          // Marge 30 € par vente : 300 € cumulés.
          _vente(a, prixReel: 40, dateVente: DateTime(2026, 12, 5)),
      ];
      final trophees = calculerTrophees(
        articles: articles,
        ventes: ventes,
        campagnesCreees: 0,
        objectifMensuel: 0,
      );
      expect(_parId(trophees, 'premiere_vente').debloque, isTrue);
      expect(_parId(trophees, 'ventes_10').debloque, isTrue);
      expect(_parId(trophees, 'ventes_50').debloque, isFalse);
      expect(
        _parId(trophees, 'ventes_50').libelleProgression,
        '10 / 50 ventes',
      );
      expect(_parId(trophees, 'benefice_100').debloque, isTrue);
      expect(_parId(trophees, 'benefice_500').debloque, isFalse);
      expect(_parId(trophees, 'benefice_500').progression, closeTo(0.6, 0.001));
      expect(_parId(trophees, 'premier_article').debloque, isTrue);
    });

    test('lot, brocante (lieu ou session), campagne, inventaire', () {
      final trophees = calculerTrophees(
        articles: [
          _article(id: 1, lieuAchat: 'Lot : carton hiver — Lille'),
          _article(id: 2, lieuAchat: 'Brocante de Lille'),
        ],
        ventes: const [],
        campagnesCreees: 1,
        objectifMensuel: 0,
        inventaireSansEcart: true,
      );
      expect(_parId(trophees, 'premier_lot').debloque, isTrue);
      expect(_parId(trophees, 'premiere_brocante').debloque, isTrue);
      expect(_parId(trophees, 'premiere_campagne').debloque, isTrue);
      expect(_parId(trophees, 'inventaire_parfait').debloque, isTrue);

      final parSession = calculerTrophees(
        articles: [_article(id: 1)],
        ventes: const [],
        campagnesCreees: 0,
        objectifMensuel: 0,
        sessionBrocanteAvecAchats: true,
      );
      expect(_parId(parSession, 'premiere_brocante').debloque, isTrue);
      expect(_parId(parSession, 'premier_lot').debloque, isFalse);
    });

    test('objectif mensuel atteint un mois donné, pas en cumul', () {
      final a1 = _article(id: 1);
      final a2 = _article(id: 2);
      // 30 € en novembre + 30 € en décembre : jamais 50 € sur un mois.
      final etale = calculerTrophees(
        articles: [a1, a2],
        ventes: [
          _vente(a1, prixReel: 40, dateVente: DateTime(2026, 11, 20)),
          _vente(a2, prixReel: 40, dateVente: DateTime(2026, 12, 5)),
        ],
        campagnesCreees: 0,
        objectifMensuel: 50,
      );
      expect(_parId(etale, 'objectif_atteint').debloque, isFalse);

      final atteint = calculerTrophees(
        articles: [a1, a2],
        ventes: [
          _vente(a1, prixReel: 40, dateVente: DateTime(2026, 12, 5)),
          _vente(a2, prixReel: 40, dateVente: DateTime(2026, 12, 6)),
        ],
        campagnesCreees: 0,
        objectifMensuel: 50,
      );
      expect(_parId(atteint, 'objectif_atteint').debloque, isTrue);
    });

    test('30 jours d’activité distincts (ajouts + ventes)', () {
      final articles = [
        for (var i = 1; i <= 30; i++)
          _article(id: i, creeLe: DateTime(2026, 11, i)),
      ];
      final trophees = calculerTrophees(
        articles: articles,
        ventes: const [],
        campagnesCreees: 0,
        objectifMensuel: 0,
      );
      expect(_parId(trophees, 'activite_30_jours').debloque, isTrue);

      final memeJour = calculerTrophees(
        articles: [for (var i = 1; i <= 30; i++) _article(id: i)],
        ventes: const [],
        campagnesCreees: 0,
        objectifMensuel: 0,
      );
      expect(_parId(memeJour, 'activite_30_jours').valeur, 1);
      expect(_parId(memeJour, 'activite_30_jours').debloque, isFalse);
    });

    test('prochain trophée : le plus proche ; null si tout débloqué', () {
      const trophees = [
        Trophee(
          id: 'a',
          titre: 'A',
          description: '',
          icone: 'vente',
          valeur: 1,
          cible: 10,
          unite: 'ventes',
        ),
        Trophee(
          id: 'b',
          titre: 'B',
          description: '',
          icone: 'vente',
          valeur: 9,
          cible: 10,
          unite: 'ventes',
        ),
        Trophee(
          id: 'c',
          titre: 'C',
          description: '',
          icone: 'vente',
          valeur: 10,
          cible: 10,
          unite: 'ventes',
        ),
      ];
      expect(prochainTrophee(trophees)?.id, 'b');
      expect(prochainTrophee([trophees.last]), isNull);
    });
  });

  group('Nouveautés (V18)', () {
    test('badge tant que la 3.0 n’a pas été consultée', () {
      expect(doitAfficherBadgeNouveautes(null), isTrue);
      expect(doitAfficherBadgeNouveautes('2.9.0'), isTrue);
      expect(doitAfficherBadgeNouveautes('3.0.0'), isFalse);
      expect(versionActuelle, '3.0.0');
    });

    test('contenu : 3.0 en tête, 2.0 en fin, versions uniques', () {
      expect(nouveautesVersions.first.version, '3.0.0');
      expect(nouveautesVersions.last.version, '2.0.0');
      final versions = nouveautesVersions.map((n) => n.version).toSet();
      expect(versions.length, nouveautesVersions.length);
      expect(nouveautesVersions.every((n) => n.points.isNotEmpty), isTrue);
    });
  });

  group('Notifications campagnes soldes (V18)', () {
    List<NotificationLocale> generer(
      DateTime maintenant, {
      List<CampagneSoldes>? campagnes,
      ReglagesNotifications? reglages,
    }) => genererNotifications(
      articles: const [],
      ventes: const [],
      objectifMensuel: 0,
      beneficeMois: 0,
      maintenant: maintenant,
      reglages: reglages ?? reglagesNotificationsDefaut(),
      campagnes: campagnes ?? [_campagne()],
    );

    test('début de campagne : notification la première semaine', () {
      final notifs = generer(DateTime(2026, 12, 11));
      final debut = notifs.where((n) => n.cle == 'campagne_debut_c1');
      expect(debut.length, 1);
      expect(debut.first.type, TypeNotification.campagneSoldes);
      expect(debut.first.route, '/soldes');
      // Deuxième semaine, loin de la fin : plus de rappel de début.
      final plusTard = generer(
        DateTime(2026, 12, 18),
        campagnes: [_campagne(fin: DateTime(2026, 12, 31))],
      );
      expect(
        plusTard.where((n) => n.cle.startsWith('campagne_debut')),
        isEmpty,
      );
    });

    test('fin proche (3 jours) puis terminée (semaine suivante)', () {
      final proche = generer(DateTime(2026, 12, 18));
      expect(
        proche.where((n) => n.cle.startsWith('campagne_fin_proche')).length,
        1,
      );
      final terminee = generer(DateTime(2026, 12, 22));
      expect(
        terminee.where((n) => n.cle.startsWith('campagne_terminee')).length,
        1,
      );
      // Plus d'une semaine après la fin : silence.
      final loin = generer(DateTime(2026, 12, 29));
      expect(
        loin.where((n) => n.type == TypeNotification.campagneSoldes),
        isEmpty,
      );
      // Campagne à venir : rien.
      final avenir = generer(DateTime(2026, 12, 5));
      expect(
        avenir.where((n) => n.type == TypeNotification.campagneSoldes),
        isEmpty,
      );
    });

    test('réglage désactivé : aucune notification campagne', () {
      final reglages = reglagesNotificationsDefaut()
        ..[TypeNotification.campagneSoldes] = false;
      final notifs = generer(DateTime(2026, 12, 11), reglages: reglages);
      expect(
        notifs.where((n) => n.type == TypeNotification.campagneSoldes),
        isEmpty,
      );
    });
  });

  group('Soldes en caisse et plan de baisses (V18)', () {
    test('caisse : prix promo pré-rempli et badge en campagne active', () {
      final panier = ajouterAuPanier(
        const [],
        _article(id: 1), // prix visé 40 €
        campagnes: [_campagne()],
        maintenant: DateTime(2026, 12, 12),
      );
      expect(panier.single.prixInitial, 40);
      expect(panier.single.prixNegocie, 32); // -20 %
      expect(panier.single.enPromo, isTrue);
      expect(panier.single.promoPourcentage, 20);
      // Le prix négocié reste modifiable, le badge suit la ligne.
      final modifie = modifierPrixPanier(panier, 1, 30);
      expect(modifie.single.prixNegocie, 30);
      expect(modifie.single.enPromo, isTrue);
    });

    test('caisse : hors campagne ou campagne terminée, prix inchangé', () {
      final sans = ajouterAuPanier(const [], _article(id: 1));
      expect(sans.single.prixNegocie, 40);
      expect(sans.single.enPromo, isFalse);

      final terminee = ajouterAuPanier(
        const [],
        _article(id: 1),
        campagnes: [_campagne()],
        maintenant: DateTime(2026, 12, 25),
      );
      expect(terminee.single.prixNegocie, 40);
      expect(terminee.single.enPromo, isFalse);
    });

    test('plan de baisses : article en campagne active exclu', () {
      final dormant = _article(id: 1, dateAchat: DateTime(2026, 10, 1));
      final autre = _article(id: 2, dateAchat: DateTime(2026, 10, 1));
      final maintenant = DateTime(2026, 12, 12);
      final avecCampagne = construirePlanBaisses(
        articles: [dormant, autre],
        maintenant: maintenant,
        campagnes: [
          _campagne(articleIds: const [1]),
        ],
      );
      expect(avecCampagne.map((l) => l.article.id), [2]);

      // Campagne terminée : l'article revient dans le plan.
      final apres = construirePlanBaisses(
        articles: [dormant, autre],
        maintenant: DateTime(2026, 12, 25),
        campagnes: [
          _campagne(articleIds: const [1]),
        ],
      );
      expect(apres.map((l) => l.article.id).toSet(), {1, 2});
    });
  });

  group('Export contacts et récap hebdo (V18)', () {
    test('CSV contacts : en-tête, types, échappement', () {
      final csv = genererCsvContacts(const [
        Contact(
          id: 'a',
          nom: 'Marie "Mimi"',
          type: TypeContact.acheteur,
          coordonnees: '@marie;75',
          note: 'Régulière',
        ),
        Contact(id: 'b', nom: 'Brocante Lille', type: TypeContact.fournisseur),
      ]);
      final lignes = csv.split('\n');
      expect(lignes.first, enteteCsvContacts);
      expect(lignes[1], '"Marie ""Mimi""";"Acheteur";"@marie;75";"Régulière"');
      expect(lignes[2], '"Brocante Lille";"Fournisseur";"";""');
      expect(genererCsvContacts(const []), enteteCsvContacts);
    });

    test('récap hebdo : fenêtre 7 jours et trophées débloqués', () {
      final a1 = _article(id: 1);
      final a2 = _article(id: 2);
      final trophees = calculerTrophees(
        articles: [a1, a2],
        ventes: [_vente(a1, prixReel: 40, dateVente: DateTime(2026, 12, 11))],
        campagnesCreees: 0,
        objectifMensuel: 0,
      );
      final texte = texteRecapHebdo(
        ventes: [
          _vente(a1, prixReel: 40, dateVente: DateTime(2026, 12, 11)),
          // Hors fenêtre (plus de 7 jours avant le 12/12).
          _vente(a2, prixReel: 100, dateVente: DateTime(2026, 12, 1)),
        ],
        trophees: trophees,
        maintenant: DateTime(2026, 12, 12),
        nomBoutique: 'Ma boutique',
      );
      expect(texte, contains('Ventes (7 derniers jours) : 1'));
      expect(texte, contains('Chiffre d’affaires : 40,00 €'));
      expect(texte, contains('Bénéfice : 30,00 €'));
      expect(texte, contains('🏆 Première vente'));
    });
  });
}
