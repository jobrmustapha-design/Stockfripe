import 'dart:convert';

import '../../../core/data/database.dart';
import '../../aide/domain/contenu_aide.dart' show normaliserRecherche;
import '../../stock/domain/anti_doublon.dart' show normaliserNom;

/// Carnet de contacts (étape 26, V16 « Clients & fournisseurs ») :
/// acheteurs et fournisseurs 100 % locaux, sans compte ni envoi.
/// Une vente peut être liée à un acheteur (depuis le reçu), un
/// article à un fournisseur (formulaire) ; les statistiques par
/// contact en découlent. Pour un fournisseur, les articles sans
/// liaison explicite dont le lieu d'achat correspond au nom du
/// contact sont aussi comptés (rapprochement prudent, jamais de
/// double compte : la liaison explicite gagne). Tout vit en
/// SharedPreferences JSON et voyage dans la sauvegarde complète
/// (liste blanche), sans migration Drift. Logique pure testée.

/// Clé SharedPreferences du carnet de contacts.
const cleContacts = 'contacts_v1';

/// Clé du mapping articleId -> acheteurId (vente unique par article).
const cleVentesAcheteur = 'ventes_acheteur_v1';

/// Clé du mapping articleId -> fournisseurId.
const cleArticlesFournisseur = 'articles_fournisseur_v1';

/// Type de contact du carnet.
enum TypeContact {
  acheteur('acheteur', 'Acheteur'),
  fournisseur('fournisseur', 'Fournisseur');

  const TypeContact(this.code, this.libelle);

  final String code;
  final String libelle;

  static TypeContact depuisCode(String? code) => TypeContact.values.firstWhere(
    (t) => t.code == code,
    orElse: () => TypeContact.acheteur,
  );
}

/// Un contact du carnet : nom, type, note et coordonnées libres
/// (téléphone, pseudo, e-mail… saisis par l'utilisateur, jamais
/// envoyés nulle part).
class Contact {
  const Contact({
    required this.id,
    required this.nom,
    required this.type,
    this.note = '',
    this.coordonnees = '',
  });

  final String id;
  final String nom;
  final TypeContact type;
  final String note;
  final String coordonnees;

  Contact copier({
    String? nom,
    TypeContact? type,
    String? note,
    String? coordonnees,
  }) => Contact(
    id: id,
    nom: nom ?? this.nom,
    type: type ?? this.type,
    note: note ?? this.note,
    coordonnees: coordonnees ?? this.coordonnees,
  );

  Map<String, Object?> versJson() => {
    'id': id,
    'nom': nom,
    'type': type.code,
    'note': note,
    'coordonnees': coordonnees,
  };

  static Contact? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final id = brut['id'];
    final nom = brut['nom'];
    if (id is! String || id.isEmpty) return null;
    if (nom is! String || nom.trim().isEmpty) return null;
    return Contact(
      id: id,
      nom: nom.trim(),
      type: TypeContact.depuisCode(brut['type'] as String?),
      note: brut['note'] is String ? brut['note'] as String : '',
      coordonnees: brut['coordonnees'] is String
          ? brut['coordonnees'] as String
          : '',
    );
  }
}

/// Validation d'une saisie de contact : nom non vide.
String? validerContact(String nom) =>
    nom.trim().isEmpty ? 'Donnez un nom au contact.' : null;

/// Ajoute un contact (nom requis), trié par nom dans le carnet.
List<Contact> ajouterContact(
  List<Contact> contacts, {
  required String nouvelId,
  required String nom,
  required TypeContact type,
  String note = '',
  String coordonnees = '',
}) {
  if (validerContact(nom) != null) return contacts;
  if (contacts.any((c) => c.id == nouvelId)) return contacts;
  return _trierContacts([
    ...contacts,
    Contact(
      id: nouvelId,
      nom: nom.trim(),
      type: type,
      note: note.trim(),
      coordonnees: coordonnees.trim(),
    ),
  ]);
}

/// Modifie un contact ; nom vide refusé (on garde l'ancien).
List<Contact> modifierContact(
  List<Contact> contacts,
  String id, {
  String? nom,
  TypeContact? type,
  String? note,
  String? coordonnees,
}) {
  return _trierContacts([
    for (final c in contacts)
      if (c.id == id)
        c.copier(
          nom: nom == null || nom.trim().isEmpty ? c.nom : nom.trim(),
          type: type,
          note: note?.trim(),
          coordonnees: coordonnees?.trim(),
        )
      else
        c,
  ]);
}

/// Supprime un contact. Ses liaisons deviennent orphelines et sont
/// ignorées partout (jamais bloquantes), comme les boutiques.
List<Contact> supprimerContact(List<Contact> contacts, String id) => [
  for (final c in contacts)
    if (c.id != id) c,
];

List<Contact> _trierContacts(List<Contact> contacts) => [...contacts]
  ..sort(
    (a, b) => normaliserRecherche(a.nom).compareTo(normaliserRecherche(b.nom)),
  );

/// Contacts d'un type donné, dans l'ordre du carnet.
List<Contact> contactsParType(List<Contact> contacts, TypeContact type) => [
  for (final c in contacts)
    if (c.type == type) c,
];

/// Recherche dans le carnet : insensible aux accents et à la casse,
/// tous les mots doivent correspondre (nom, note ou coordonnées),
/// filtre de type optionnel.
List<Contact> rechercherContacts(
  List<Contact> contacts,
  String requete, {
  TypeContact? type,
}) {
  final base = type == null ? contacts : contactsParType(contacts, type);
  final mots = normaliserRecherche(requete)
      .split(RegExp(r'\s+'))
      .where((m) => m.isNotEmpty)
      .toList();
  if (mots.isEmpty) return base;
  return [
    for (final c in base)
      if (mots.every(
        (m) =>
            normaliserRecherche(c.nom).contains(m) ||
            normaliserRecherche(c.note).contains(m) ||
            normaliserRecherche(c.coordonnees).contains(m),
      ))
        c,
  ];
}

/// Contact par id, ou null s'il n'existe plus / type différent.
Contact? contactParId(List<Contact> contacts, String? id, {TypeContact? type}) {
  if (id == null) return null;
  for (final c in contacts) {
    if (c.id == id && (type == null || c.type == type)) return c;
  }
  return null;
}

/// Mapping articleId -> contactId (acheteur de la vente ou
/// fournisseur de l'article, selon la clé utilisée).
typedef LiaisonsContact = Map<int, String>;

/// Lie un article à un contact ; contactId null/vide = délier.
LiaisonsContact lierContact(
  LiaisonsContact mapping, {
  required int articleId,
  required String? contactId,
}) {
  final propre = contactId?.trim() ?? '';
  if (propre.isEmpty) {
    if (!mapping.containsKey(articleId)) return mapping;
    return {...mapping}..remove(articleId);
  }
  if (mapping[articleId] == propre) return mapping;
  return {...mapping, articleId: propre};
}

/// Contact lié à un article, ou null si non lié, supprimé, ou si
/// son type ne correspond pas à celui attendu.
Contact? contactDeArticle(
  LiaisonsContact mapping,
  int articleId,
  List<Contact> contacts, {
  TypeContact? type,
}) => contactParId(contacts, mapping[articleId], type: type);

/// Fournisseur rapproché par le lieu d'achat : le nom du contact
/// (normalisé, au moins 3 caractères) apparaît dans le lieu
/// normalisé, ou l'inverse. Prudence : jamais de rapprochement sur
/// un lieu vide ou un nom trop court.
Contact? fournisseurParLieu(List<Contact> contacts, String lieuAchat) {
  final lieu = normaliserNom(lieuAchat);
  if (lieu.length < 3) return null;
  for (final c in contactsParType(contacts, TypeContact.fournisseur)) {
    final nom = normaliserNom(c.nom);
    if (nom.length < 3) continue;
    if (lieu.contains(nom) || nom.contains(lieu)) return c;
  }
  return null;
}

/// Statistiques d'un contact, alimentées par les liaisons.
class StatsContact {
  const StatsContact({
    required this.contact,
    required this.ventes,
    required this.chiffreAffaires,
    required this.benefice,
    required this.articlesAchetes,
    required this.capital,
    required this.enStock,
  });

  final Contact contact;

  /// Acheteur : ventes liées. Fournisseur : 0.
  final int ventes;

  /// Acheteur : somme des prix réels des ventes liées.
  final double chiffreAffaires;

  /// Acheteur : bénéfice des ventes liées (marge réelle).
  final double benefice;

  /// Fournisseur : articles liés (explicite ou lieu rapproché).
  final int articlesAchetes;

  /// Fournisseur : capital d'achat investi chez lui.
  final double capital;

  /// Fournisseur : articles encore en stock parmi les siens.
  final int enStock;
}

/// Stats de tout le carnet, dans l'ordre des contacts. Un article
/// n'est compté que pour un seul fournisseur : liaison explicite
/// d'abord, sinon premier rapprochement par lieu.
List<StatsContact> statsParContact({
  required List<Contact> contacts,
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required LiaisonsContact liaisonsAcheteur,
  required LiaisonsContact liaisonsFournisseur,
}) {
  // Fournisseur effectif de chaque article (id contact ou null).
  final fournisseurDe = <int, String?>{};
  for (final a in articles) {
    final explicite = contactDeArticle(
      liaisonsFournisseur,
      a.id,
      contacts,
      type: TypeContact.fournisseur,
    );
    fournisseurDe[a.id] =
        explicite?.id ?? fournisseurParLieu(contacts, a.lieuAchat)?.id;
  }

  return [
    for (final contact in contacts)
      if (contact.type == TypeContact.acheteur)
        _statsAcheteur(contact, ventes, liaisonsAcheteur)
      else
        _statsFournisseur(contact, articles, fournisseurDe),
  ];
}

StatsContact _statsAcheteur(
  Contact contact,
  List<VenteAvecArticle> ventes,
  LiaisonsContact liaisons,
) {
  final siennes = ventes.where((v) => liaisons[v.article.id] == contact.id);
  return StatsContact(
    contact: contact,
    ventes: siennes.length,
    chiffreAffaires: siennes.fold<double>(0, (t, v) => t + v.vente.prixReel),
    benefice: siennes.fold<double>(0, (t, v) => t + v.margeReelle),
    articlesAchetes: 0,
    capital: 0,
    enStock: 0,
  );
}

StatsContact _statsFournisseur(
  Contact contact,
  List<Article> articles,
  Map<int, String?> fournisseurDe,
) {
  final siens = articles.where((a) => fournisseurDe[a.id] == contact.id);
  return StatsContact(
    contact: contact,
    ventes: 0,
    chiffreAffaires: 0,
    benefice: 0,
    articlesAchetes: siens.length,
    capital: siens.fold<double>(0, (t, a) => t + a.prixAchat),
    enStock: siens.where((a) => a.statut != StatutArticle.vendu.code).length,
  );
}

/// Sérialise le carnet (JSON liste de contacts).
String encoderContacts(List<Contact> contacts) =>
    jsonEncode([for (final c in contacts) c.versJson()]);

/// Lecture tolérante : entrées illisibles ignorées, doublons d'id
/// écartés, carnet trié par nom.
List<Contact> decoderContacts(String? brut) {
  if (brut == null || brut.isEmpty) return const [];
  try {
    final decode = jsonDecode(brut);
    if (decode is! List) return const [];
    final contacts = <Contact>[];
    final ids = <String>{};
    for (final e in decode) {
      final c = Contact.depuisJson(e);
      if (c != null && ids.add(c.id)) contacts.add(c);
    }
    return _trierContacts(contacts);
  } catch (_) {
    return const [];
  }
}

/// Sérialise un mapping de liaisons (JSON id article -> id contact).
String encoderLiaisonsContact(LiaisonsContact mapping) =>
    jsonEncode({for (final e in mapping.entries) '${e.key}': e.value});

/// Lecture tolérante des liaisons.
LiaisonsContact decoderLiaisonsContact(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final mapping = <int, String>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      final contact = e.value;
      if (id != null && id > 0 && contact is String && contact.isNotEmpty) {
        mapping[id] = contact;
      }
    }
    return mapping;
  } catch (_) {
    return const {};
  }
}
