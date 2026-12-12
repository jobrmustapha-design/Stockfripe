import '../../../core/data/database.dart';

/// Anti-doublon à l'ajout (étape 17, V8) : avertissement non
/// bloquant quand un article actif très similaire existe déjà.
/// Logique pure testée, seuils prudents pour éviter les faux
/// positifs (deux articles différents ne doivent pas alerter).

const _accents = <String, String>{
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ÿ': 'y',
  'ñ': 'n',
  'œ': 'oe',
  'æ': 'ae',
};

/// Normalise un nom pour comparaison : minuscules, accents retirés,
/// ponctuation remplacée par des espaces, espaces réduits.
/// « Veste en Jean ! » et « veste  en jean » deviennent identiques.
String normaliserNom(String nom) {
  final buffer = StringBuffer();
  for (final caractere in nom.toLowerCase().split('')) {
    final remplace = _accents[caractere] ?? caractere;
    for (final c in remplace.split('')) {
      final code = c.codeUnitAt(0);
      final alphanumerique =
          (code >= 97 && code <= 122) || (code >= 48 && code <= 57);
      buffer.write(alphanumerique ? c : ' ');
    }
  }
  return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Distance d'édition (Levenshtein) entre deux chaînes normalisées.
int _distanceEdition(String a, String b) {
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var precedente = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final courante = <int>[i];
    for (var j = 1; j <= b.length; j++) {
      final substitution = precedente[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      final suppression = precedente[j] + 1;
      final insertion = courante[j - 1] + 1;
      courante.add(
        [substitution, suppression, insertion].reduce((x, y) => x < y ? x : y),
      );
    }
    precedente = courante;
  }
  return precedente[b.length];
}

/// Similarité de deux noms normalisés, entre 0 et 1 : maximum du
/// ratio d'édition et du recouvrement de mots (Jaccard). Un nom
/// entièrement contenu dans l'autre (mots) vaut au moins 0,9.
double similariteNoms(String a, String b) {
  final na = normaliserNom(a);
  final nb = normaliserNom(b);
  if (na.isEmpty || nb.isEmpty) return 0;
  if (na == nb) return 1;
  final longueurMax = na.length > nb.length ? na.length : nb.length;
  final ratioEdition = 1 - _distanceEdition(na, nb) / longueurMax;
  final motsA = na.split(' ').toSet();
  final motsB = nb.split(' ').toSet();
  final intersection = motsA.intersection(motsB).length;
  final union = motsA.union(motsB).length;
  var jaccard = union == 0 ? 0.0 : intersection / union;
  final contenu =
      motsA.difference(motsB).isEmpty || motsB.difference(motsA).isEmpty;
  if (contenu && jaccard > 0) {
    // « Veste jean » dans « Veste jean slim » : très proche, mais pas
    // identique — borné à 0,9 pour rester sous le seuil « quasi sûr ».
    jaccard = jaccard < 0.9 ? 0.9 : jaccard;
  }
  return ratioEdition > jaccard ? ratioEdition : jaccard;
}

/// Prix d'achat « proches » : écart ≤ 20 % du plus élevé ou ≤ 2 €.
bool prixProches(double a, double b) {
  final ecart = (a - b).abs();
  if (ecart <= 2) return true;
  final reference = a > b ? a : b;
  return reference > 0 && ecart / reference <= 0.2;
}

/// Un doublon probable trouvé dans le stock actif.
class DoublonProbable {
  const DoublonProbable({required this.article, required this.similarite});

  final Article article;

  /// Similarité des noms (0 à 1).
  final double similarite;
}

/// Cherche les articles actifs très similaires au nouvel article.
///
/// Règles (prudentes) :
/// - similarité des noms ≥ 0,85 exigée ;
/// - si la similarité est < 0,95, les prix d'achat doivent aussi
///   être proches (même nom mais prix très différent = probablement
///   un autre article, pas d'alerte) ;
/// - articles vendus et [exclureId] (modification) ignorés.
/// Résultats triés par similarité décroissante.
List<DoublonProbable> trouverDoublons({
  required String nom,
  required double prixAchat,
  required List<Article> articles,
  int? exclureId,
}) {
  if (normaliserNom(nom).isEmpty) return const [];
  final trouves = <DoublonProbable>[];
  for (final a in articles) {
    if (a.statut == StatutArticle.vendu.code) continue;
    if (exclureId != null && a.id == exclureId) continue;
    final similarite = similariteNoms(nom, a.nom);
    if (similarite < 0.85) continue;
    if (similarite < 0.95 && !prixProches(prixAchat, a.prixAchat)) continue;
    trouves.add(DoublonProbable(article: a, similarite: similarite));
  }
  trouves.sort((a, b) => b.similarite.compareTo(a.similarite));
  return trouves;
}
