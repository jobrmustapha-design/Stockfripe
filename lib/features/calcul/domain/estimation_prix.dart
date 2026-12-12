import '../../../core/data/database.dart';
import '../../stock/domain/anti_doublon.dart';

/// Estimation de prix de vente par l'historique (étape 22, V12) :
/// suggestion basée uniquement sur TES ventes passées comparables
/// (nom proche ou même catégorie). Aucune donnée externe, aucune
/// estimation inventée : sous 2 ventes comparables, on le dit.
/// Logique pure testée.

/// Seuil de similarité de nom pour considérer une vente comparable
/// par le nom (plus bas que l'anti-doublon : ici on cherche des
/// articles du même type, pas des doublons).
const seuilSimilariteEstimation = 0.55;

/// Nombre minimal de ventes comparables pour estimer honnêtement.
const ventesComparablesMinimum = 2;

/// Base de comparaison retenue pour l'estimation.
enum BaseEstimation {
  /// Ventes d'articles au nom proche.
  nomProche('articles au nom proche'),

  /// Ventes de la même catégorie.
  memeCategorie('ventes de la même catégorie');

  const BaseEstimation(this.libelle);

  final String libelle;
}

/// Résultat d'estimation : soit une suggestion chiffrée, soit un
/// constat honnête de manque d'historique.
class EstimationPrix {
  const EstimationPrix({
    required this.nombreComparables,
    this.base,
    this.prixSuggere,
    this.prixMedian,
    this.fourchetteBas,
    this.fourchetteHaut,
    this.delaiMoyenJours,
  });

  /// Nombre de ventes comparables trouvées (meilleur groupe).
  final int nombreComparables;

  /// Base retenue, null si historique insuffisant.
  final BaseEstimation? base;

  /// Prix suggéré (médiane des prix vendus comparables, arrondie
  /// au centime), null si historique insuffisant.
  final double? prixSuggere;

  /// Médiane brute des prix vendus comparables.
  final double? prixMedian;

  /// Fourchette observée : quartiles Q1–Q3 si au moins 4 ventes,
  /// sinon min–max. Null si historique insuffisant.
  final double? fourchetteBas;
  final double? fourchetteHaut;

  /// Délai moyen achat → vente des comparables, en jours (≥ 0).
  final double? delaiMoyenJours;

  bool get suffisante => prixSuggere != null;
}

double _mediane(List<double> valeursTriees) {
  final n = valeursTriees.length;
  final milieu = n ~/ 2;
  if (n.isOdd) return valeursTriees[milieu];
  return (valeursTriees[milieu - 1] + valeursTriees[milieu]) / 2;
}

/// Percentile par interpolation linéaire (méthode « type 7 »).
double _percentile(List<double> valeursTriees, double p) {
  if (valeursTriees.length == 1) return valeursTriees.first;
  final rang = p * (valeursTriees.length - 1);
  final bas = rang.floor();
  final haut = rang.ceil();
  if (bas == haut) return valeursTriees[bas];
  final fraction = rang - bas;
  return valeursTriees[bas] +
      (valeursTriees[haut] - valeursTriees[bas]) * fraction;
}

EstimationPrix _estimerDepuis(
  List<VenteAvecArticle> comparables,
  BaseEstimation base,
) {
  final prix = [for (final v in comparables) v.vente.prixReel]..sort();
  final mediane = _mediane(prix);
  final bas = prix.length >= 4 ? _percentile(prix, 0.25) : prix.first;
  final haut = prix.length >= 4 ? _percentile(prix, 0.75) : prix.last;
  final delaiMoyen =
      comparables
          .map((v) => v.delaiVenteJours < 0 ? 0 : v.delaiVenteJours)
          .reduce((a, b) => a + b) /
      comparables.length;
  return EstimationPrix(
    nombreComparables: comparables.length,
    base: base,
    // Arrondi au centime : un prix suggéré propre à appliquer.
    prixSuggere: (mediane * 100).round() / 100,
    prixMedian: mediane,
    fourchetteBas: bas,
    fourchetteHaut: haut,
    delaiMoyenJours: delaiMoyen,
  );
}

/// Estime un prix de vente pour un article de nom [nom] et de
/// catégorie [categorie] à partir des ventes passées [ventes].
///
/// Règles, dans l'ordre :
/// 1. ventes au nom proche (similarité ≥ 0,55), si au moins 2 ;
/// 2. sinon ventes de la même catégorie (normalisée, hors
///    « Divers » trop large), si au moins 2 ;
/// 3. sinon historique insuffisant : aucun prix n'est inventé.
/// L'article [exclureArticleId] (modification) et les prix de vente
/// ≤ 0 sont ignorés.
EstimationPrix estimerPrixParHistorique({
  required String nom,
  required String categorie,
  required List<VenteAvecArticle> ventes,
  int? exclureArticleId,
}) {
  final valides = [
    for (final v in ventes)
      if (v.vente.prixReel > 0 && v.article.id != exclureArticleId) v,
  ];

  final parNom = [
    for (final v in valides)
      if (similariteNoms(nom, v.article.nom) >= seuilSimilariteEstimation) v,
  ];
  if (parNom.length >= ventesComparablesMinimum) {
    return _estimerDepuis(parNom, BaseEstimation.nomProche);
  }

  final categoriePropre = normaliserNom(categorie);
  final parCategorie = (categoriePropre.isEmpty || categoriePropre == 'divers')
      ? const <VenteAvecArticle>[]
      : [
          for (final v in valides)
            if (normaliserNom(v.article.categorie) == categoriePropre) v,
        ];
  if (parCategorie.length >= ventesComparablesMinimum) {
    return _estimerDepuis(parCategorie, BaseEstimation.memeCategorie);
  }

  return EstimationPrix(
    nombreComparables: parNom.length > parCategorie.length
        ? parNom.length
        : parCategorie.length,
  );
}
