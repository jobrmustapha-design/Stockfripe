import 'dart:convert';

/// Historique des prix visés (étape 21, V11 « Terrain ») : chaque
/// changement de prix visé d'un article est enregistré localement
/// (SharedPreferences JSON par article, aucune migration Drift) avec
/// sa source. Logique pure testée.

/// Clé SharedPreferences de l'historique des prix.
const cleHistoriquePrix = 'historique_prix_v1';

/// Nombre maximum d'entrées conservées par article.
const nombreEntreesHistoriqueMax = 30;

/// Source d'un changement de prix visé.
enum SourceChangementPrix {
  formulaire('Formulaire'),
  baisseDormant('Baisse stock dormant'),
  prixPsychologique('Prix psychologique'),
  creation('Prix initial');

  const SourceChangementPrix(this.libelle);
  final String libelle;

  static SourceChangementPrix depuisCode(String? code) =>
      SourceChangementPrix.values.firstWhere(
        (s) => s.name == code,
        orElse: () => SourceChangementPrix.formulaire,
      );
}

/// Un changement de prix visé : date, ancien, nouveau, source.
class ChangementPrix {
  const ChangementPrix({
    required this.date,
    required this.ancienPrix,
    required this.nouveauPrix,
    required this.source,
  });

  final DateTime date;

  /// Prix visé avant changement (null = aucun prix visé).
  final double? ancienPrix;

  /// Prix visé après changement (null = prix visé retiré).
  final double? nouveauPrix;

  final SourceChangementPrix source;

  Map<String, Object?> versJson() => {
    'date': date.toIso8601String(),
    'ancien': ancienPrix,
    'nouveau': nouveauPrix,
    'source': source.name,
  };

  /// Lecture tolérante d'une entrée JSON (null si illisible).
  static ChangementPrix? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final dateBrute = brut['date'];
    final date = dateBrute is String ? DateTime.tryParse(dateBrute) : null;
    if (date == null) return null;
    double? prix(Object? v) => v is num ? v.toDouble() : null;
    return ChangementPrix(
      date: date,
      ancienPrix: prix(brut['ancien']),
      nouveauPrix: prix(brut['nouveau']),
      source: SourceChangementPrix.depuisCode(brut['source'] as String?),
    );
  }
}

/// Historique complet : id d'article -> changements (plus récent
/// d'abord dans chaque liste).
typedef HistoriquePrix = Map<int, List<ChangementPrix>>;

/// Vrai si deux prix sont « égaux » au centime (null = pas de prix).
bool prixEgaux(double? a, double? b) {
  if (a == null || b == null) return a == b;
  return (a - b).abs() < 0.005;
}

/// Enregistre un changement si le prix a réellement changé.
/// Retourne le nouvel historique (inchangé si pas de changement),
/// liste triée plus récent d'abord et plafonnée.
HistoriquePrix enregistrerChangementPrix(
  HistoriquePrix historique, {
  required int articleId,
  required double? ancienPrix,
  required double? nouveauPrix,
  required SourceChangementPrix source,
  DateTime? date,
}) {
  if (prixEgaux(ancienPrix, nouveauPrix)) return historique;
  final entrees = [
    ChangementPrix(
      date: date ?? DateTime.now(),
      ancienPrix: ancienPrix,
      nouveauPrix: nouveauPrix,
      source: source,
    ),
    ...?historique[articleId],
  ]..sort((a, b) => b.date.compareTo(a.date));
  return {
    ...historique,
    articleId: entrees.take(nombreEntreesHistoriqueMax).toList(),
  };
}

/// Variation totale en % entre le premier prix connu et le prix
/// actuel (null si non calculable : pas d'historique, prix de départ
/// absent ou nul, prix actuel absent).
double? variationTotalePourcent(
  List<ChangementPrix> entrees,
  double? prixActuel,
) {
  if (entrees.isEmpty || prixActuel == null) return null;
  final triees = [...entrees]..sort((a, b) => a.date.compareTo(b.date));
  final depart = triees.first.ancienPrix ?? triees.first.nouveauPrix;
  if (depart == null || depart <= 0) return null;
  return (prixActuel - depart) / depart * 100;
}

/// Sérialise l'historique (JSON id -> liste d'entrées).
String encoderHistoriquePrix(HistoriquePrix historique) => jsonEncode({
  for (final e in historique.entries)
    '${e.key}': [for (final c in e.value) c.versJson()],
});

/// Lecture tolérante : entrées illisibles ignorées, listes triées
/// plus récent d'abord et plafonnées.
HistoriquePrix decoderHistoriquePrix(String? brut) {
  if (brut == null || brut.isEmpty) return const {};
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return const {};
    final historique = <int, List<ChangementPrix>>{};
    for (final e in decode.entries) {
      final id = int.tryParse('${e.key}');
      if (id == null || id <= 0 || e.value is! List) continue;
      final entrees = <ChangementPrix>[
        for (final brutEntree in e.value as List)
          ?ChangementPrix.depuisJson(brutEntree),
      ]..sort((a, b) => b.date.compareTo(a.date));
      if (entrees.isNotEmpty) {
        historique[id] = entrees.take(nombreEntreesHistoriqueMax).toList();
      }
    }
    return historique;
  } catch (_) {
    return const {};
  }
}
