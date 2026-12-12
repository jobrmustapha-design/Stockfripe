import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/activite/domain/journal_activite.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde_auto.dart';
import 'package:stockfripe/features/notifications/domain/notification_locale.dart';
import 'package:stockfripe/features/stock/domain/anti_doublon.dart';
import 'package:stockfripe/features/ventes/domain/recu_vente.dart';

Article _article({
  int id = 1,
  String nom = 'Veste en jean',
  double prixAchat = 8,
  String statut = 'en_stock',
  String lieuAchat = '',
  DateTime? creeLe,
  DateTime? dateAchat,
}) {
  return Article(
    id: id,
    nom: nom,
    categorie: 'Vêtements',
    dateAchat: dateAchat ?? DateTime(2026, 12, 1),
    prixAchat: prixAchat,
    lieuAchat: lieuAchat,
    statut: statut,
    prixVenteVise: null,
    fraisEnvoiEstime: 0,
    autresFrais: 0,
    plateforme: '',
    photoPath: null,
    creeLe: creeLe ?? DateTime(2026, 12, 1, 10),
  );
}

VenteAvecArticle _vente({
  int id = 3,
  Article? article,
  double prixReel = 45,
  double fraisReels = 5,
  String plateforme = 'Vinted',
  DateTime? dateVente,
}) {
  return VenteAvecArticle(
    vente: Vente(
      id: id,
      articleId: article?.id ?? 1,
      prixReel: prixReel,
      dateVente: dateVente ?? DateTime(2026, 12, 12),
      fraisReels: fraisReels,
      plateforme: plateforme,
    ),
    article: article ?? _article(statut: 'vendu'),
  );
}

void main() {
  group('reçu de vente (étape 17)', () {
    test('numéro dérivé REC-AAAAMMJJ-id, stable et unique', () {
      expect(numeroRecu(DateTime(2026, 12, 12), 3), 'REC-20261212-3');
      expect(numeroRecu(DateTime(2026, 1, 5), 42), 'REC-20260105-42');
      expect(
        numeroRecu(DateTime(2026, 12, 12), 3),
        isNot(numeroRecu(DateTime(2026, 12, 12), 4)),
      );
    });

    test('texte formaté : boutique, code, prix, frais, mention honnête', () {
      final recu = construireRecu(_vente(), boutique: 'Fripe de Léa');
      expect(recu.numero, 'REC-20261212-3');
      expect(recu.codeArticle, 'SF-0001');
      expect(recu.netVendeur, 40);
      expect(recu.texte, contains('REÇU DE VENTE'));
      expect(recu.texte, contains('Fripe de Léa'));
      expect(recu.texte, contains('N° REC-20261212-3'));
      expect(recu.texte, contains('Article : Veste en jean (SF-0001)'));
      expect(recu.texte, contains('Plateforme : Vinted'));
      expect(recu.texte, contains('Date : 12/12/2026'));
      expect(recu.texte, contains('Prix de vente : 45,00 €'));
      expect(recu.texte, contains('Frais : 5,00 €'));
      expect(
        recu.texte,
        contains('Vente entre particuliers — TVA non applicable'),
      );
      // Pas de fausse facture : ni TVA chiffrée, ni SIRET.
      expect(recu.texte, isNot(contains('SIRET')));
      expect(recu.texte, isNot(contains('TTC')));
    });

    test('replis : boutique vide, plateforme vide, frais nuls', () {
      final recu = construireRecu(
        _vente(plateforme: '  ', fraisReels: 0),
        boutique: ' ',
      );
      expect(recu.boutique, 'Ma boutique');
      expect(recu.plateforme, 'Non renseignée');
      expect(recu.texte, isNot(contains('Frais :')));
    });
  });

  group('journal d’activité (étape 17)', () {
    final maintenant = DateTime(2026, 12, 12, 18);

    test('événements dérivés, triés du plus récent au plus ancien', () {
      final journal = construireJournal(
        articles: [
          _article(id: 1, creeLe: DateTime(2026, 12, 10, 9)),
          _article(
            id: 2,
            nom: 'Console rétro',
            statut: 'vendu',
            creeLe: DateTime(2026, 12, 8, 9),
          ),
        ],
        ventes: [
          _vente(
            article: _article(id: 2, nom: 'Console rétro', statut: 'vendu'),
            dateVente: DateTime(2026, 12, 12, 15),
          ),
        ],
        reposts: {1: DateTime(2026, 12, 11, 12), 99: DateTime(2026, 12, 12)},
      );
      // Repost d'un article absent ignoré.
      expect(journal.length, 4);
      expect(journal.first.type, TypeEvenement.vente);
      expect(journal.first.titre, 'Vendu : Console rétro');
      expect(journal.first.route, '/ventes/recu/3');
      expect(journal[1].type, TypeEvenement.repost);
      expect(journal[2].type, TypeEvenement.articleAjoute);
      expect(journal.last.date, DateTime(2026, 12, 8, 9));
    });

    test('lots regroupés en un événement par lot et par jour', () {
      final journal = construireJournal(
        articles: [
          _article(
            id: 1,
            nom: 'Pull',
            prixAchat: 4,
            lieuAchat: 'Lot : Brocante du dimanche — Lyon',
            creeLe: DateTime(2026, 12, 6, 10),
          ),
          _article(
            id: 2,
            nom: 'Robe',
            prixAchat: 6,
            lieuAchat: 'Lot : Brocante du dimanche — Lyon',
            creeLe: DateTime(2026, 12, 6, 10, 5),
          ),
          _article(
            id: 3,
            nom: 'Sac',
            prixAchat: 5,
            lieuAchat: 'Lot : Brocante du dimanche — Lyon',
            creeLe: DateTime(2026, 12, 7, 10),
          ),
        ],
        ventes: const [],
        reposts: const {},
      );
      expect(journal.length, 2);
      final lotDimanche = journal.firstWhere(
        (e) => e.detail.contains('2 article(s)'),
      );
      expect(lotDimanche.type, TypeEvenement.lotCree);
      expect(lotDimanche.titre, 'Lot créé : Brocante du dimanche');
      expect(lotDimanche.detail, contains('coût total 10,00 €'));
    });

    test('regroupement par jour et libellés relatifs', () {
      final journal = construireJournal(
        articles: [
          _article(id: 1, creeLe: DateTime(2026, 12, 12, 8)),
          _article(id: 2, nom: 'Sac', creeLe: DateTime(2026, 12, 11, 8)),
          _article(id: 3, nom: 'Pull', creeLe: DateTime(2026, 12, 1, 8)),
        ],
        ventes: const [],
        reposts: const {},
      );
      final groupes = regrouperParJour(journal, maintenant: maintenant);
      expect(groupes.map((g) => g.libelle), [
        "Aujourd'hui",
        'Hier',
        '01/12/2026',
      ]);
      expect(
        libelleJourActivite(DateTime(2026, 12, 12), maintenant),
        "Aujourd'hui",
      );
    });

    test('journal vide sans données', () {
      expect(
        construireJournal(
          articles: const [],
          ventes: const [],
          reposts: const {},
        ),
        isEmpty,
      );
    });
  });

  group('sauvegarde protégée (étape 17)', () {
    final maintenant = DateTime(2026, 12, 12, 9);

    test('régénération : 1 fois par jour, seulement avec des données', () {
      expect(
        doitRegenererSauvegardeAuto(
          derniereAuto: null,
          maintenant: maintenant,
          aDesDonnees: true,
        ),
        isTrue,
      );
      expect(
        doitRegenererSauvegardeAuto(
          derniereAuto: DateTime(2026, 12, 12, 7),
          maintenant: maintenant,
          aDesDonnees: true,
        ),
        isFalse,
        reason: 'déjà faite aujourd’hui',
      );
      expect(
        doitRegenererSauvegardeAuto(
          derniereAuto: DateTime(2026, 12, 11, 23),
          maintenant: maintenant,
          aDesDonnees: true,
        ),
        isTrue,
        reason: 'jour précédent',
      );
      expect(
        doitRegenererSauvegardeAuto(
          derniereAuto: null,
          maintenant: maintenant,
          aDesDonnees: false,
        ),
        isFalse,
        reason: 'pas de données, pas d’écrasement',
      );
    });

    test('rappel export : > 7 jours ou jamais, masquage respecté', () {
      bool rappel({DateTime? export, DateTime? masque, bool donnees = true}) {
        return doitRappelerExport(
          dernierExportManuel: export,
          maintenant: maintenant,
          aDesDonnees: donnees,
          rappelMasqueLe: masque,
        );
      }

      expect(rappel(), isTrue, reason: 'jamais exporté');
      expect(rappel(export: DateTime(2026, 12, 10)), isFalse);
      expect(
        rappel(export: DateTime(2026, 12, 5, 9)),
        isFalse,
        reason: 'exactement 7 jours : pas encore',
      );
      expect(rappel(export: DateTime(2026, 12, 4)), isTrue);
      expect(rappel(donnees: false), isFalse);
      expect(
        rappel(masque: DateTime(2026, 12, 11)),
        isFalse,
        reason: 'masqué récemment',
      );
      expect(
        rappel(masque: DateTime(2026, 12, 1)),
        isTrue,
        reason: 'masquage expiré',
      );
    });

    test('libellés de dates et lecture tolérante', () {
      expect(libelleDateSauvegarde(null, maintenant), 'jamais');
      expect(libelleDateSauvegarde(maintenant, maintenant), "aujourd'hui");
      expect(libelleDateSauvegarde(DateTime(2026, 12, 11), maintenant), 'hier');
      expect(
        libelleDateSauvegarde(DateTime(2026, 12, 2), maintenant),
        'il y a 10 jours',
      );
      expect(lireDateSauvegarde(null), isNull);
      expect(lireDateSauvegarde('nimporte quoi'), isNull);
      expect(
        lireDateSauvegarde('2026-12-12T09:00:00'),
        DateTime(2026, 12, 12, 9),
      );
    });

    test('notification de rappel générée et réglable', () {
      List<NotificationLocale> generer(ReglagesNotifications reglages) {
        return genererNotifications(
          articles: const [],
          ventes: const [],
          objectifMensuel: 0,
          beneficeMois: 0,
          maintenant: maintenant,
          reglages: reglages,
          aDesDonnees: true,
        );
      }

      final avec = generer(reglagesNotificationsDefaut());
      expect(avec.length, 1);
      expect(avec.single.type, TypeNotification.sauvegarde);
      expect(avec.single.route, '/compte');

      final sans = generer(
        reglagesNotificationsDefaut()..[TypeNotification.sauvegarde] = false,
      );
      expect(sans, isEmpty);
    });
  });

  group('anti-doublon (étape 17)', () {
    test('normalisation : casse, accents, ponctuation, espaces', () {
      expect(normaliserNom('  Veste  en Jean ! '), 'veste en jean');
      expect(normaliserNom('Console rétro'), 'console retro');
      expect(normaliserNom('Œuvre d’art'), 'oeuvre d art');
      expect(similariteNoms('Console rétro', 'console retro'), 1);
    });

    test('même nom normalisé : alerte, article vendu ignoré', () {
      final doublons = trouverDoublons(
        nom: 'veste en jean',
        prixAchat: 9,
        articles: [
          _article(id: 1),
          _article(id: 2, statut: 'vendu'),
        ],
      );
      expect(doublons.length, 1);
      expect(doublons.single.article.id, 1);
    });

    test('nom proche + prix proche : alerte ; prix lointain : silence', () {
      final existant = _article(nom: 'Veste jean slim', prixAchat: 10);
      expect(
        trouverDoublons(nom: 'Veste jean', prixAchat: 11, articles: [existant]),
        isNotEmpty,
      );
      expect(
        trouverDoublons(nom: 'Veste jean', prixAchat: 60, articles: [existant]),
        isEmpty,
        reason: 'similarité < 0,95 et prix très différent',
      );
    });

    test('faux positifs évités : articles différents', () {
      expect(
        trouverDoublons(
          nom: 'Veste en cuir',
          prixAchat: 8,
          articles: [_article(nom: 'Veste en jean')],
        ),
        isEmpty,
      );
      expect(
        trouverDoublons(
          nom: 'Robe rouge',
          prixAchat: 8,
          articles: [_article(nom: 'Robe bleue')],
        ),
        isEmpty,
      );
      expect(
        trouverDoublons(nom: '   ', prixAchat: 8, articles: [_article()]),
        isEmpty,
      );
    });

    test('prix proches : 2 € ou 20 %', () {
      expect(prixProches(10, 12), isTrue);
      expect(prixProches(100, 120), isTrue);
      expect(prixProches(100, 130), isFalse);
      expect(prixProches(5, 8), isFalse);
    });
  });
}
