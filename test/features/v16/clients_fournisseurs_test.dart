import 'package:flutter_test/flutter_test.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/features/compte/domain/articles_boutique.dart';
import 'package:stockfripe/features/compte/domain/boutiques.dart';
import 'package:stockfripe/features/compte/domain/sauvegarde.dart';
import 'package:stockfripe/features/contacts/domain/contacts.dart';
import 'package:stockfripe/features/depenses/domain/depenses_boutique.dart';
import 'package:stockfripe/features/stock/domain/selection_stock.dart';

Article _article({
  required int id,
  String nom = 'Veste en jean',
  String statut = 'en_vente',
  double prixAchat = 10,
  String lieuAchat = '',
}) => Article(
  id: id,
  nom: nom,
  categorie: 'Vêtements',
  dateAchat: DateTime(2026, 11, 1),
  prixAchat: prixAchat,
  lieuAchat: lieuAchat,
  statut: statut,
  prixVenteVise: 40,
  fraisEnvoiEstime: 0,
  autresFrais: 0,
  plateforme: '',
  creeLe: DateTime(2026, 11, 1),
);

VenteAvecArticle _vente(Article article, double prixReel, double frais) =>
    VenteAvecArticle(
      vente: Vente(
        id: article.id,
        articleId: article.id,
        prixReel: prixReel,
        dateVente: DateTime(2026, 12, 1),
        fraisReels: frais,
        plateforme: 'Vinted',
      ),
      article: article,
    );

Depense _depense(int id, double montant) => Depense(
  id: id,
  libelle: 'Cartons',
  montant: montant,
  date: DateTime(2026, 12, 5),
  categorie: 'emballage',
  note: '',
  creeLe: DateTime(2026, 12, 5),
);

void main() {
  group('Carnet de contacts (V16)', () {
    test('ajout trié par nom, nom vide et id en double refusés', () {
      var contacts = ajouterContact(
        const [],
        nouvelId: 'c2',
        nom: 'Zoé',
        type: TypeContact.acheteur,
      );
      contacts = ajouterContact(
        contacts,
        nouvelId: 'c1',
        nom: 'Émile',
        type: TypeContact.fournisseur,
        note: 'Vide-grenier du dimanche',
        coordonnees: '@emile.fripe',
      );
      expect(contacts.map((c) => c.nom), ['Émile', 'Zoé']);
      expect(contacts.first.note, 'Vide-grenier du dimanche');
      // Nom vide : inchangé.
      expect(
        ajouterContact(
          contacts,
          nouvelId: 'c3',
          nom: '  ',
          type: TypeContact.acheteur,
        ).length,
        2,
      );
      // Id déjà présent : inchangé.
      expect(
        ajouterContact(
          contacts,
          nouvelId: 'c1',
          nom: 'Autre',
          type: TypeContact.acheteur,
        ).length,
        2,
      );
      expect(validerContact(''), isNotNull);
      expect(validerContact('Marie'), isNull);
    });

    test('modification (nom vide gardé) et suppression', () {
      var contacts = ajouterContact(
        const [],
        nouvelId: 'c1',
        nom: 'Marie',
        type: TypeContact.acheteur,
      );
      contacts = modifierContact(contacts, 'c1', nom: ' ', note: 'Fidèle');
      expect(contacts.single.nom, 'Marie');
      expect(contacts.single.note, 'Fidèle');
      contacts = modifierContact(
        contacts,
        'c1',
        nom: 'Marie D.',
        type: TypeContact.fournisseur,
      );
      expect(contacts.single.nom, 'Marie D.');
      expect(contacts.single.type, TypeContact.fournisseur);
      expect(supprimerContact(contacts, 'c1'), isEmpty);
      expect(supprimerContact(contacts, 'inconnu').length, 1);
    });

    test('recherche sans accents, mots multiples, filtre type', () {
      final contacts = [
        const Contact(
          id: 'c1',
          nom: 'Élise Martin',
          type: TypeContact.acheteur,
          note: 'Achète du vintage',
        ),
        const Contact(
          id: 'c2',
          nom: 'Brocante de Lille',
          type: TypeContact.fournisseur,
          coordonnees: 'stand 12',
        ),
        const Contact(
          id: 'c3',
          nom: 'Elisa',
          type: TypeContact.fournisseur,
        ),
      ];
      expect(rechercherContacts(contacts, 'elise').single.id, 'c1');
      expect(rechercherContacts(contacts, 'vintage').single.id, 'c1');
      expect(rechercherContacts(contacts, 'stand 12').single.id, 'c2');
      expect(
        rechercherContacts(
          contacts,
          'eli',
          type: TypeContact.fournisseur,
        ).single.id,
        'c3',
      );
      expect(rechercherContacts(contacts, '').length, 3);
      expect(rechercherContacts(contacts, 'introuvable'), isEmpty);
      expect(contactsParType(contacts, TypeContact.acheteur).length, 1);
    });

    test('JSON aller-retour, lecture tolerante, doublons écartés', () {
      final contacts = [
        const Contact(
          id: 'c1',
          nom: 'Marie',
          type: TypeContact.acheteur,
          note: 'Note',
          coordonnees: 'marie@exemple.fr',
        ),
      ];
      final relus = decoderContacts(encoderContacts(contacts));
      expect(relus.single.nom, 'Marie');
      expect(relus.single.coordonnees, 'marie@exemple.fr');
      expect(decoderContacts(null), isEmpty);
      expect(decoderContacts('pas du json'), isEmpty);
      expect(decoderContacts('{"a":1}'), isEmpty);
      final tolerant = decoderContacts(
        '[{"id":"c1","nom":"A","type":"fournisseur"},'
        '{"id":"c1","nom":"Doublon"},'
        '{"id":"","nom":"Sans id"},'
        '{"id":"c2","nom":"  "},'
        '"illisible"]',
      );
      expect(tolerant.single.nom, 'A');
      expect(tolerant.single.type, TypeContact.fournisseur);
    });
  });

  group('Liaisons et statistiques contacts (V16)', () {
    final marie = const Contact(
      id: 'ach1',
      nom: 'Marie',
      type: TypeContact.acheteur,
    );
    final brocante = const Contact(
      id: 'fou1',
      nom: 'Brocante de Lille',
      type: TypeContact.fournisseur,
    );
    final grossiste = const Contact(
      id: 'fou2',
      nom: 'Grossiste Nord',
      type: TypeContact.fournisseur,
    );
    final contacts = [marie, brocante, grossiste];

    test('lier, délier, contact supprimé ou mauvais type ignoré', () {
      var mapping = lierContact(const {}, articleId: 1, contactId: 'ach1');
      expect(mapping, {1: 'ach1'});
      expect(
        contactDeArticle(mapping, 1, contacts, type: TypeContact.acheteur),
        marie,
      );
      // Mauvais type attendu : ignoré.
      expect(
        contactDeArticle(mapping, 1, contacts, type: TypeContact.fournisseur),
        isNull,
      );
      // Contact supprimé : ignoré, pas bloquant.
      expect(contactDeArticle(mapping, 1, const []), isNull);
      mapping = lierContact(mapping, articleId: 1, contactId: null);
      expect(mapping, isEmpty);
      expect(
        decoderLiaisonsContact(encoderLiaisonsContact({2: 'ach1'})),
        {2: 'ach1'},
      );
      expect(decoderLiaisonsContact('{"x":"ach1","3":42}'), isEmpty);
    });

    test('stats acheteur : ventes liées, CA, bénéfice', () {
      final a1 = _article(id: 1, statut: 'vendu', prixAchat: 10);
      final a2 = _article(id: 2, statut: 'vendu', prixAchat: 20);
      final a3 = _article(id: 3, statut: 'vendu', prixAchat: 5);
      final stats = statsParContact(
        contacts: contacts,
        articles: [a1, a2, a3],
        ventes: [_vente(a1, 40, 2), _vente(a2, 50, 0), _vente(a3, 30, 0)],
        liaisonsAcheteur: const {1: 'ach1', 2: 'ach1'},
        liaisonsFournisseur: const {},
      );
      final marieStats = stats.firstWhere((s) => s.contact.id == 'ach1');
      expect(marieStats.ventes, 2);
      expect(marieStats.chiffreAffaires, 90);
      expect(marieStats.benefice, 28 + 30);
    });

    test('stats fournisseur : explicite gagne, lieu rapproché sinon', () {
      final articles = [
        // Liaison explicite au grossiste, lieu = brocante : explicite gagne.
        _article(id: 1, prixAchat: 10, lieuAchat: 'Brocante de Lille'),
        // Sans liaison, lieu rapproché de la brocante.
        _article(id: 2, prixAchat: 20, lieuAchat: 'brocante de lille, stand 4'),
        // Vendu, lieu rapproché.
        _article(
          id: 3,
          statut: 'vendu',
          prixAchat: 5,
          lieuAchat: 'Brocante de Lille',
        ),
        // Aucun rapport.
        _article(id: 4, prixAchat: 7, lieuAchat: 'Vide-grenier de Roubaix'),
      ];
      final stats = statsParContact(
        contacts: contacts,
        articles: articles,
        ventes: const [],
        liaisonsAcheteur: const {},
        liaisonsFournisseur: const {1: 'fou2'},
      );
      final brocanteStats = stats.firstWhere((s) => s.contact.id == 'fou1');
      expect(brocanteStats.articlesAchetes, 2);
      expect(brocanteStats.capital, 25);
      expect(brocanteStats.enStock, 1);
      final grossisteStats = stats.firstWhere((s) => s.contact.id == 'fou2');
      expect(grossisteStats.articlesAchetes, 1);
      expect(grossisteStats.capital, 10);
    });

    test('rapprochement lieu prudent : vide ou nom trop court', () {
      expect(fournisseurParLieu(contacts, ''), isNull);
      expect(fournisseurParLieu(contacts, 'Roubaix'), isNull);
      // Lieu court contenu dans le nom du fournisseur : rapproché.
      expect(fournisseurParLieu(contacts, 'Lille')?.id, 'fou1');
      expect(
        fournisseurParLieu(contacts, 'Brocante de Lille')?.id,
        'fou1',
      );
      final court = [
        const Contact(id: 'x', nom: 'Al', type: TypeContact.fournisseur),
      ];
      expect(fournisseurParLieu(court, 'Al'), isNull);
    });
  });

  group('Sélection multiple du stock (V16)', () {
    test('cocher/décocher et restriction aux visibles', () {
      var selection = basculerSelection(const {}, 1);
      selection = basculerSelection(selection, 2);
      expect(selection, {1, 2});
      selection = basculerSelection(selection, 1);
      expect(selection, {2});
      final visibles = [_article(id: 2), _article(id: 3)];
      expect(selectionVisible({2, 9}, visibles), {2});
    });

    test('rattachement en lot puis détachement en lot', () {
      var mapping = rattacherArticlesEnLot(
        const {9: 'autre'},
        articleIds: [1, 2, 3],
        boutiqueId: 'principale',
      );
      expect(mapping, {9: 'autre', 1: 'principale', 2: 'principale', 3: 'principale'});
      mapping = rattacherArticlesEnLot(
        mapping,
        articleIds: [1, 3],
        boutiqueId: null,
      );
      expect(mapping, {9: 'autre', 2: 'principale'});
    });

    test('repost en lot : les vendus sont écartés', () {
      final articles = [
        _article(id: 1),
        _article(id: 2, statut: 'vendu'),
        _article(id: 3, statut: 'en_stock'),
      ];
      final repostables = articlesRepostablesEnLot(articles, {1, 2, 3});
      expect(repostables.map((a) => a.id), [1, 3]);
    });
  });

  group('Dépenses par boutique (V16)', () {
    final boutiques = EtatBoutiques.depuisNomExistant('Ma Fripe').ajouter(
      nom: 'Fripe Pro',
      nouvelId: 'pro',
    );

    test('rattacher, filtrer, boutique supprimée = sans boutique', () {
      var mapping = rattacherDepense(
        const {},
        depenseId: 1,
        boutiqueId: 'principale',
      );
      mapping = rattacherDepense(mapping, depenseId: 2, boutiqueId: 'pro');
      final depenses = [_depense(1, 10), _depense(2, 20), _depense(3, 5)];
      expect(
        filtrerDepensesParBoutique(depenses, mapping, boutiques, null).length,
        3,
      );
      expect(
        filtrerDepensesParBoutique(
          depenses,
          mapping,
          boutiques,
          'principale',
        ).single.id,
        1,
      );
      expect(
        filtrerDepensesParBoutique(
          depenses,
          mapping,
          boutiques,
          filtreSansBoutique,
        ).single.id,
        3,
      );
      // Boutique supprimée : la dépense retombe en « Sans boutique ».
      final sansPro = boutiques.supprimer('pro');
      expect(boutiqueDeDepense(mapping, 2, sansPro), isNull);
      mapping = rattacherDepense(mapping, depenseId: 1, boutiqueId: null);
      expect(mapping.containsKey(1), isFalse);
      expect(
        decoderDepensesBoutique(encoderDepensesBoutique(mapping)),
        mapping,
      );
      expect(decoderDepensesBoutique('nimporte quoi'), isEmpty);
    });

    test('totaux et stats boutique avec dépenses et net', () {
      final depenses = [_depense(1, 10), _depense(2, 20), _depense(3, 5)];
      const mapping = {1: 'principale', 2: 'pro'};
      expect(
        totalDepensesBoutique(
          depenses: depenses,
          mapping: mapping,
          boutiques: boutiques,
          boutiqueId: 'pro',
        ),
        20,
      );
      expect(
        totalDepensesBoutique(
          depenses: depenses,
          mapping: mapping,
          boutiques: boutiques,
          boutiqueId: null,
        ),
        5,
      );
      final article = _article(id: 1, statut: 'vendu', prixAchat: 10);
      final stats = statsParBoutique(
        articles: [article],
        ventes: [_vente(article, 40, 0)],
        mapping: const {1: 'principale'},
        boutiques: boutiques,
        depenses: depenses,
        mappingDepenses: mapping,
      );
      final principale = stats.firstWhere(
        (s) => s.boutiqueId == 'principale',
      );
      expect(principale.benefice, 30);
      expect(principale.depenses, 10);
      expect(principale.beneficeApresDepenses, 20);
      // Groupe « Sans boutique » présent grâce à la dépense non rattachée.
      final sans = stats.firstWhere((s) => s.boutiqueId == null);
      expect(sans.depenses, 5);
    });
  });

  group('Sauvegarde contacts et dépenses boutique (V16)', () {
    test('nouvelles clés en liste blanche, format v2 inchangé', () {
      expect(clesEtatLocalSauvegarde, contains(cleContacts));
      expect(clesEtatLocalSauvegarde, contains(cleVentesAcheteur));
      expect(clesEtatLocalSauvegarde, contains(cleArticlesFournisseur));
      expect(clesEtatLocalSauvegarde, contains(cleDepensesBoutique));
      expect(versionSauvegarde, 2);
    });
  });
}
