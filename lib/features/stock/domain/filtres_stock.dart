import '../../../core/data/database.dart';
import 'dormants.dart';

/// Filtres et tris avancés du stock (étape 14, V5). Logique pure
/// testée ; la recherche texte et le filtre de statut restent côté
/// base (observerArticles), catégorie/plateforme/dormants/tri ici.

/// Critères de filtrage/tri appliqués à la liste affichée.
class CriteresStock {
  const CriteresStock({
    this.categorie,
    this.plateforme,
    this.dormantsSeuls = false,
    this.tri = TriArticles.dateRecente,
    required this.maintenant,
    this.reposts = const {},
  });

  final String? categorie;
  final String? plateforme;
  final bool dormantsSeuls;
  final TriArticles tri;
  final DateTime maintenant;
  final Map<int, DateTime> reposts;

  /// Au moins un filtre avancé actif (pour le bouton réinitialiser).
  bool get filtresActifs =>
      categorie != null || plateforme != null || dormantsSeuls;
}

/// Marge potentielle d'un article : prix visé (ou prix d'achat à
/// défaut) − prix d'achat − frais estimés.
double margePotentielle(Article a) =>
    (a.prixVenteVise ?? a.prixAchat) -
    a.prixAchat -
    a.fraisEnvoiEstime -
    a.autresFrais;

/// Applique filtres puis tri. Ne modifie pas la liste d'origine.
List<Article> filtrerTrierArticles(
  List<Article> articles,
  CriteresStock criteres,
) {
  bool memeValeur(String a, String? b) =>
      b == null || a.trim().toLowerCase() == b.trim().toLowerCase();

  final filtres = articles.where((a) {
    if (!memeValeur(a.categorie, criteres.categorie)) return false;
    if (!memeValeur(a.plateforme, criteres.plateforme)) return false;
    if (criteres.dormantsSeuls &&
        !estDormant(a, criteres.maintenant, criteres.reposts[a.id])) {
      return false;
    }
    return true;
  }).toList();

  int parDateAsc(Article a, Article b) => a.dateAchat.compareTo(b.dateAchat);
  filtres.sort((a, b) {
    final resultat = switch (criteres.tri) {
      TriArticles.dateRecente => b.dateAchat.compareTo(a.dateAchat),
      TriArticles.dateAncienne || TriArticles.anciennete => parDateAsc(a, b),
      TriArticles.prixCroissant => a.prixAchat.compareTo(b.prixAchat),
      TriArticles.prixDecroissant => b.prixAchat.compareTo(a.prixAchat),
      TriArticles.nom => a.nom.toLowerCase().compareTo(b.nom.toLowerCase()),
      TriArticles.margePotentielle => margePotentielle(
        b,
      ).compareTo(margePotentielle(a)),
    };
    // Égalité : le plus ancien d'abord (stable et prévisible).
    return resultat != 0 ? resultat : parDateAsc(a, b);
  });
  return filtres;
}

/// Catégories présentes dans le stock, triées A-Z.
List<String> categoriesDisponibles(List<Article> articles) =>
    _valeursTriees(articles.map((a) => a.categorie));

/// Plateformes présentes dans le stock, triées A-Z.
List<String> plateformesDisponibles(List<Article> articles) =>
    _valeursTriees(articles.map((a) => a.plateforme));

List<String> _valeursTriees(Iterable<String> valeurs) {
  final uniques = <String, String>{};
  for (final v in valeurs) {
    final propre = v.trim();
    if (propre.isEmpty) continue;
    uniques.putIfAbsent(propre.toLowerCase(), () => propre);
  }
  return uniques.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
}
