import 'dart:convert';

import '../../../core/data/database.dart';
import '../../calcul/domain/calcul_marge.dart';

/// Sauvegarde / restauration complète en JSON (étape 12, V3 ;
/// format v2 « sauvegarde complète » étape 24, V14).
///
/// Différenciant vs concurrents : vos données vous appartiennent, le
/// fichier est à vous (partage/collage), rien ne transite par un serveur.
/// Format versionné, validation stricte à la lecture : une restauration
/// ne remplace jamais les données sans confirmation explicite (UI).
/// Rétrocompatibilité stricte : les sauvegardes v1 (sans état local,
/// sans dépenses pour les plus anciennes) restent restaurables.

/// Version du format de sauvegarde écrit par cette version de l'app.
const versionSauvegarde = 2;

/// Clés d'état local (SharedPreferences, valeurs texte) incluses dans
/// la sauvegarde complète v2 : dates de repost, historique des prix,
/// journal des articles, session d'inventaire, recherches récentes,
/// plateformes personnalisées, réglages et lues de notifications,
/// profils boutiques, rattachement des articles aux boutiques,
/// rappels de repost planifiés (V15), carnet de contacts et ses
/// liaisons acheteur/fournisseur, dépenses par boutique (V16),
/// campagnes soldes et objectifs par boutique (V17).
/// Liste blanche : toute autre clé d'un fichier
/// restauré est ignorée (jamais d'écriture arbitraire dans les prefs).
/// `notifications_lues_v1` est stockée en liste côté prefs : elle est
/// sérialisée en JSON dans la sauvegarde et reconvertie à la
/// restauration.
const clesEtatLocalSauvegarde = <String>{
  'reposts_v1',
  'historique_prix_v1',
  'journal_article_v1',
  'inventaire_v1',
  'recherches_recentes_v1',
  'plateformes_v1',
  'notifications_reglages_v1',
  'notifications_lues_v1',
  'boutiques_v1',
  'articles_boutique_v1',
  'rappels_repost_v1',
  'contacts_v1',
  'ventes_acheteur_v1',
  'articles_fournisseur_v1',
  'depenses_boutique_v1',
  'campagnes_soldes_v1',
  'objectifs_boutique_v1',
};

/// Contenu décodé et validé d'une sauvegarde.
class Sauvegarde {
  const Sauvegarde({
    required this.exporteLe,
    required this.articles,
    required this.ventes,
    required this.profilsFrais,
    required this.preferences,
    this.depenses = const [],
    this.etatLocal = const {},
  });

  final DateTime exporteLe;
  final List<Article> articles;
  final List<Vente> ventes;
  final List<ProfilFrais> profilsFrais;

  /// Dépenses annexes (étape 19, V9). Absentes des anciennes
  /// sauvegardes : liste vide à la lecture, rétrocompatible.
  final List<Depense> depenses;

  /// Préférences locales (nom de boutique, cotisations, objectif…),
  /// valeurs JSON simples (String/num/bool).
  final Map<String, Object?> preferences;

  /// État local complet (v2) : valeurs texte des clés de
  /// [clesEtatLocalSauvegarde]. Absent des sauvegardes v1 : vide.
  final Map<String, String> etatLocal;

  String get resume =>
      '${articles.length} article(s), ${ventes.length} vente(s), '
      '${profilsFrais.length} profil(s) de frais'
      '${depenses.isEmpty ? '' : ', ${depenses.length} dépense(s)'}';
}

/// Sérialise toutes les données en JSON indenté, prêt à partager.
String encoderSauvegarde({
  required List<Article> articles,
  required List<Vente> ventes,
  required List<ProfilFrais> profilsFrais,
  required Map<String, Object?> preferences,
  required DateTime maintenant,
  List<Depense> depenses = const [],
  Map<String, String> etatLocal = const {},
}) {
  final donnees = <String, Object?>{
    'application': 'Margeo',
    'version': versionSauvegarde,
    'exporteLe': maintenant.toIso8601String(),
    'articles': [
      for (final a in articles)
        {
          'id': a.id,
          'nom': a.nom,
          'categorie': a.categorie,
          'dateAchat': a.dateAchat.toIso8601String(),
          'prixAchat': a.prixAchat,
          'lieuAchat': a.lieuAchat,
          'statut': a.statut,
          'prixVenteVise': a.prixVenteVise,
          'fraisEnvoiEstime': a.fraisEnvoiEstime,
          'autresFrais': a.autresFrais,
          'plateforme': a.plateforme,
          'photoPath': a.photoPath,
          'creeLe': a.creeLe.toIso8601String(),
        },
    ],
    'ventes': [
      for (final v in ventes)
        {
          'id': v.id,
          'articleId': v.articleId,
          'prixReel': v.prixReel,
          'dateVente': v.dateVente.toIso8601String(),
          'fraisReels': v.fraisReels,
          'plateforme': v.plateforme,
        },
    ],
    'profilsFrais': [
      for (final p in profilsFrais)
        {
          'plateforme': p.plateforme,
          'pourcentage': p.pourcentage,
          'fixe': p.fixe,
        },
    ],
    'depenses': [
      for (final d in depenses)
        {
          'id': d.id,
          'libelle': d.libelle,
          'montant': d.montant,
          'date': d.date.toIso8601String(),
          'categorie': d.categorie,
          'note': d.note,
          'creeLe': d.creeLe.toIso8601String(),
        },
    ],
    'preferences': preferences,
    // État local complet (v2), clés en liste blanche uniquement.
    'etatLocal': {
      for (final e in etatLocal.entries)
        if (clesEtatLocalSauvegarde.contains(e.key)) e.key: e.value,
    },
  };
  return const JsonEncoder.withIndent('  ').convert(donnees);
}

/// Décode et valide une sauvegarde. Lève [FormatException] avec un
/// message en français si le contenu n'est pas une sauvegarde valide.
Sauvegarde decoderSauvegarde(String texte) {
  Object? brut;
  try {
    brut = jsonDecode(texte);
  } catch (_) {
    throw const FormatException('Ce texte n’est pas du JSON valide.');
  }
  if (brut is! Map<String, Object?>) {
    throw const FormatException('Sauvegarde illisible : objet attendu.');
  }
  // Les sauvegardes créées sous l'ancien nom (StockFripe) restent valides.
  if (brut['application'] != 'Margeo' && brut['application'] != 'StockFripe') {
    throw const FormatException('Ce fichier n’est pas une sauvegarde Margeo.');
  }
  final version = brut['version'];
  if (version is! int || version < 1 || version > versionSauvegarde) {
    throw const FormatException(
      'Version de sauvegarde non prise en charge par cette version '
      'de l’application.',
    );
  }

  final racine = brut;
  List<Map<String, Object?>> liste(String cle) {
    final valeur = racine[cle];
    if (valeur == null) return const [];
    if (valeur is! List) {
      throw FormatException(
        'Sauvegarde invalide : « $cle » doit être '
        'une liste.',
      );
    }
    return [
      for (final e in valeur)
        if (e is Map<String, Object?>)
          e
        else
          throw FormatException(
            'Sauvegarde invalide : élément de « $cle » illisible.',
          ),
    ];
  }

  double nombre(Map<String, Object?> m, String cle, {double defaut = 0}) {
    final v = m[cle];
    if (v == null) return defaut;
    if (v is num) return v.toDouble();
    throw FormatException(
      'Sauvegarde invalide : « $cle » doit être '
      'un nombre.',
    );
  }

  int entier(Map<String, Object?> m, String cle) {
    final v = m[cle];
    if (v is int) return v;
    if (v is num) return v.toInt();
    throw FormatException(
      'Sauvegarde invalide : « $cle » doit être '
      'un entier.',
    );
  }

  String chaine(Map<String, Object?> m, String cle, {String defaut = ''}) {
    final v = m[cle];
    if (v == null) return defaut;
    if (v is String) return v;
    throw FormatException(
      'Sauvegarde invalide : « $cle » doit être '
      'du texte.',
    );
  }

  DateTime date(Map<String, Object?> m, String cle) {
    final v = m[cle];
    final parsee = v is String ? DateTime.tryParse(v) : null;
    if (parsee == null) {
      throw FormatException(
        'Sauvegarde invalide : date « $cle » '
        'illisible.',
      );
    }
    return parsee;
  }

  final articles = [
    for (final m in liste('articles'))
      Article(
        id: entier(m, 'id'),
        nom: chaine(m, 'nom'),
        categorie: chaine(m, 'categorie', defaut: 'Divers'),
        dateAchat: date(m, 'dateAchat'),
        prixAchat: nombre(m, 'prixAchat'),
        lieuAchat: chaine(m, 'lieuAchat'),
        statut: chaine(m, 'statut', defaut: StatutArticle.enStock.code),
        prixVenteVise: m['prixVenteVise'] == null
            ? null
            : nombre(m, 'prixVenteVise'),
        fraisEnvoiEstime: nombre(m, 'fraisEnvoiEstime'),
        autresFrais: nombre(m, 'autresFrais'),
        plateforme: chaine(m, 'plateforme'),
        photoPath: m['photoPath'] is String ? m['photoPath'] as String : null,
        creeLe: m['creeLe'] == null ? date(m, 'dateAchat') : date(m, 'creeLe'),
      ),
  ];
  final idsArticles = articles.map((a) => a.id).toSet();
  if (idsArticles.length != articles.length) {
    throw const FormatException(
      'Sauvegarde invalide : identifiants d’articles en double.',
    );
  }

  final ventes = [
    for (final m in liste('ventes'))
      Vente(
        id: entier(m, 'id'),
        articleId: entier(m, 'articleId'),
        prixReel: nombre(m, 'prixReel'),
        dateVente: date(m, 'dateVente'),
        fraisReels: nombre(m, 'fraisReels'),
        plateforme: chaine(m, 'plateforme'),
      ),
  ];
  for (final v in ventes) {
    if (!idsArticles.contains(v.articleId)) {
      throw const FormatException(
        'Sauvegarde invalide : une vente référence un article absent.',
      );
    }
  }

  final profils = [
    for (final m in liste('profilsFrais'))
      ProfilFrais(
        plateforme: chaine(m, 'plateforme'),
        pourcentage: nombre(m, 'pourcentage'),
        fixe: nombre(m, 'fixe'),
      ),
  ];

  // Dépenses annexes (V9) : clé absente dans les anciennes
  // sauvegardes → liste vide, lecture rétrocompatible.
  final depenses = [
    for (final m in liste('depenses'))
      Depense(
        id: entier(m, 'id'),
        libelle: chaine(m, 'libelle'),
        montant: nombre(m, 'montant'),
        date: date(m, 'date'),
        categorie: chaine(m, 'categorie', defaut: 'autre'),
        note: chaine(m, 'note'),
        creeLe: m['creeLe'] == null ? date(m, 'date') : date(m, 'creeLe'),
      ),
  ];
  final idsDepenses = depenses.map((d) => d.id).toSet();
  if (idsDepenses.length != depenses.length) {
    throw const FormatException(
      'Sauvegarde invalide : identifiants de dépenses en double.',
    );
  }

  final prefsBrutes = brut['preferences'];
  final preferences = <String, Object?>{};
  if (prefsBrutes is Map<String, Object?>) {
    for (final e in prefsBrutes.entries) {
      final v = e.value;
      if (v is String || v is num || v is bool) {
        preferences[e.key] = v;
      }
    }
  }

  // État local complet (v2) : absent des sauvegardes v1 → vide.
  // Validation stricte tout-ou-rien : un type inattendu rejette toute
  // la sauvegarde ; les clés hors liste blanche sont ignorées.
  final etatLocal = <String, String>{};
  final etatBrut = brut['etatLocal'];
  if (etatBrut != null) {
    if (etatBrut is! Map<String, Object?>) {
      throw const FormatException(
        'Sauvegarde invalide : « etatLocal » doit être un objet.',
      );
    }
    for (final e in etatBrut.entries) {
      if (!clesEtatLocalSauvegarde.contains(e.key)) continue;
      final v = e.value;
      if (v is! String) {
        throw FormatException(
          'Sauvegarde invalide : état local « ${e.key} » illisible.',
        );
      }
      etatLocal[e.key] = v;
    }
  }

  final exporteLeBrut = brut['exporteLe'];
  return Sauvegarde(
    exporteLe: exporteLeBrut is String
        ? DateTime.tryParse(exporteLeBrut) ?? DateTime.now()
        : DateTime.now(),
    articles: articles,
    ventes: ventes,
    profilsFrais: profils,
    preferences: preferences,
    depenses: depenses,
    etatLocal: etatLocal,
  );
}
