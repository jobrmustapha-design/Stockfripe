import 'dart:convert';

import '../../../core/data/database.dart';
import '../../depenses/domain/depenses_boutique.dart';
import 'boutiques.dart';

/// Articles par boutique (étape 25, V15) : chaque article peut être
/// rattaché à un profil boutique, via un mapping SharedPreferences
/// articleId -> boutiqueId, sans migration Drift. Le formulaire
/// propose le sélecteur (défaut : boutique active), le stock se
/// filtre par boutique, Mon compte affiche les stats par boutique.
/// Non rattaché (ou boutique supprimée) = « Sans boutique ».
/// Le mapping voyage dans la sauvegarde complète (liste blanche).
/// Logique pure testée.

/// Clé SharedPreferences du mapping article -> boutique.
const cleArticlesBoutique = 'articles_boutique_v1';

/// Valeur de filtre « sans boutique » (distincte d'un id réel).
const filtreSansBoutique = '__sans_boutique__';

/// Mapping articleId -> boutiqueId.
typedef ArticlesBoutique = Map<int, String>;

/// Rattache un article à une boutique ; boutiqueId null/vide =
/// détacher (retour à « Sans boutique »).
ArticlesBoutique rattacherArticle(
  ArticlesBoutique mapping, {
  required int articleId,
  required String? boutiqueId,
}) {
  final propre = boutiqueId?.trim() ?? '';
  if (propre.isEmpty) {
    if (!mapping.containsKey(articleId)) return mapping;
    return {...mapping}..remove(articleId);
  }
  if (mapping[articleId] == propre) return mapping;
  return {...mapping, articleId: propre};
}

/// Boutique d'un article, ou null si non rattaché ou si la boutique
/// rattachée n'existe plus (supprimée depuis).
String? boutiqueDeArticle(
  ArticlesBoutique mapping,
  int articleId,
  EtatBoutiques boutiques,
) {
  final id = mapping[articleId];
  if (id == null) return null;
  return boutiques.boutiques.any((b) => b.id == id) ? id : null;
}

/// Filtre du stock par boutique : [filtre] null = toutes,
/// [filtreSansBoutique] = non rattachés, sinon l'id d'une boutique.
List<Article> filtrerArticlesParBoutique(
  List<Article> articles,
  ArticlesBoutique mapping,
  EtatBoutiques boutiques,
  String? filtre,
) {
  if (filtre == null) return articles;
  return [
    for (final a in articles)
      if (filtre == filtreSansBoutique
          ? boutiqueDeArticle(mapping, a.id, boutiques) == null
          : boutiqueDeArticle(mapping, a.id, boutiques) == filtre)
        a,
  ];
}

/// Statistiques d'une boutique (ou du groupe « Sans boutique »).
class StatsBoutique {
  const StatsBoutique({
    required this.boutiqueId,
    required this.nom,
    required this.articles,
    required this.actifs,
    required this.ventes,
    required this.benefice,
    this.depenses = 0,
  });

  /// Id de la boutique, null pour « Sans boutique ».
  final String? boutiqueId;
  final String nom;

  /// Articles rattachés (actifs + vendus).
  final int articles;

  /// Articles encore en stock.
  final int actifs;

  /// Ventes réalisées.
  final int ventes;

  /// Bénéfice des ventes (prix réel − achat − frais réels).
  final double benefice;

  /// Dépenses annexes rattachées à la boutique (V16, toutes dates).
  final double depenses;

  /// Bénéfice après dépenses de la boutique.
  double get beneficeApresDepenses => benefice - depenses;
}

/// Stats par boutique, dans l'ordre des profils, plus le groupe
/// « Sans boutique » en dernier s'il contient des articles.
/// Une boutique sans article rattaché apparaît avec des zéros
/// (visible dans Mon compte dès sa création).
List<StatsBoutique> statsParBoutique({
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required ArticlesBoutique mapping,
  required EtatBoutiques boutiques,
  List<Depense> depenses = const [],
  DepensesBoutique mappingDepenses = const {},
}) {
  StatsBoutique calculer(String? boutiqueId, String nom) {
    bool concerne(Article a) =>
        boutiqueDeArticle(mapping, a.id, boutiques) == boutiqueId;
    final siens = articles.where(concerne).toList();
    final sesVentes = ventes.where((v) => concerne(v.article)).toList();
    return StatsBoutique(
      boutiqueId: boutiqueId,
      nom: nom,
      articles: siens.length,
      actifs: siens.where((a) => a.statut != StatutArticle.vendu.code).length,
      ventes: sesVentes.length,
      benefice: sesVentes.fold<double>(0, (t, v) => t + v.margeReelle),
      depenses: totalDepensesBoutique(
        depenses: depenses,
        mapping: mappingDepenses,
        boutiques: boutiques,
        boutiqueId: boutiqueId,
      ),
    );
  }

  final stats = [
    for (final b in boutiques.boutiques) calculer(b.id, b.nomAffiche),
  ];
  final sansBoutique = calculer(null, 'Sans boutique');
  if (sansBoutique.articles > 0 || sansBoutique.depenses > 0) {
    stats.add(sansBoutique);
  }
  return stats;
}

/// Sérialise le mapping (JSON id article -> id boutique).
String encoderArticlesBoutique(ArticlesBoutique mapping) =>
    jsonEncode({for (final e in mapping.entries) '${e.key}': e.value});

/// Lecture tolérante : entrées illisibles ignorées.
ArticlesBoutique decoderArticlesBoutique(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final mapping = <int, String>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      final boutique = e.value;
      if (id != null && id > 0 && boutique is String && boutique.isNotEmpty) {
        mapping[id] = boutique;
      }
    }
    return mapping;
  } catch (_) {
    return const {};
  }
}
