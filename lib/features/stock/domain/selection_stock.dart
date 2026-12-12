import '../../../core/data/database.dart';
import '../../compte/domain/articles_boutique.dart';

/// Sélection multiple du stock (étape 26, V16) : cocher plusieurs
/// articles pour les rattacher à une boutique en lot ou les marquer
/// repostés en lot. Logique pure testée ; l'écran ne fait qu'appeler
/// ces fonctions puis les notifiers existants (un seul enregistrement
/// par action en lot).

/// Coche ou décoche un article dans la sélection.
Set<int> basculerSelection(Set<int> selection, int articleId) =>
    selection.contains(articleId)
    ? ({...selection}..remove(articleId))
    : {...selection, articleId};

/// « Tout cocher » (V17) : coche tous les articles visibles ;
/// si tout est déjà coché, décoche tout (bascule). Les articles
/// masqués par un filtre ne sont jamais cochés.
Set<int> toutCocherOuDecocher(Set<int> selection, List<Article> visibles) {
  final ids = visibles.map((a) => a.id).toSet();
  final dejaTout = ids.isNotEmpty && ids.every(selection.contains);
  return dejaTout ? const {} : ids;
}

/// Ne garde que les articles encore visibles (filtres/recherche) :
/// une sélection ne doit jamais agir sur un article masqué.
Set<int> selectionVisible(Set<int> selection, List<Article> visibles) {
  final ids = visibles.map((a) => a.id).toSet();
  return selection.intersection(ids);
}

/// Rattache en lot les articles sélectionnés à une boutique
/// (null = détacher, retour à « Sans boutique »).
ArticlesBoutique rattacherArticlesEnLot(
  ArticlesBoutique mapping, {
  required Iterable<int> articleIds,
  required String? boutiqueId,
}) {
  var resultat = mapping;
  for (final id in articleIds) {
    resultat = rattacherArticle(
      resultat,
      articleId: id,
      boutiqueId: boutiqueId,
    );
  }
  return resultat;
}

/// Articles sélectionnés pouvant être repostés : les vendus sont
/// écartés (on ne reposte pas une annonce vendue).
List<Article> articlesRepostablesEnLot(
  List<Article> articles,
  Set<int> selection,
) => [
  for (final a in articles)
    if (selection.contains(a.id) && a.statut != StatutArticle.vendu.code) a,
];
