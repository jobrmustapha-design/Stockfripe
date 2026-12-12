import '../../../core/data/database.dart';
import '../../calcul/domain/prix_plancher.dart';

/// Bilan pro (étape 10, V1-1/V1-3/V1-4) : compteur DAC7, objectif
/// mensuel, répartition par plateforme et stock dormant.
/// Fonctions pures testées ; estimations indicatives, pas un conseil
/// fiscal.

/// Seuils DAC7 (transmission par les plateformes) : 30 ventes et
/// 2 000 € de CA sur l'année civile, par plateforme.
const seuilDac7Ventes = 30;
const seuilDac7Ca = 2000.0;

/// Compteur DAC7 d'une plateforme pour l'année en cours.
class CompteurDac7 {
  const CompteurDac7({
    required this.plateforme,
    required this.nombreVentes,
    required this.chiffreAffaires,
  });

  final String plateforme;
  final int nombreVentes;
  final double chiffreAffaires;

  double get progressionVentes => nombreVentes / seuilDac7Ventes;
  double get progressionCa => chiffreAffaires / seuilDac7Ca;

  /// Progression la plus avancée des deux seuils (0 à 1+).
  double get progressionMax =>
      progressionVentes > progressionCa ? progressionVentes : progressionCa;

  /// Les deux seuils sont dépassés : transmission probable.
  bool get seuilsDepasses =>
      nombreVentes > seuilDac7Ventes && chiffreAffaires > seuilDac7Ca;

  /// On approche d'au moins un seuil (≥ 80 %).
  bool get approche => !seuilsDepasses && progressionMax >= 0.8;
}

/// Compteurs DAC7 par plateforme, année de [maintenant] uniquement,
/// triés par progression décroissante.
List<CompteurDac7> compteursDac7(
  List<VenteAvecArticle> ventes,
  DateTime maintenant,
) {
  final parPlateforme = <String, ({int ventes, double ca})>{};
  for (final v in ventes) {
    if (v.vente.dateVente.year != maintenant.year) continue;
    final nom = v.vente.plateforme.trim().isEmpty
        ? 'Non renseignée'
        : v.vente.plateforme;
    final actuel = parPlateforme[nom] ?? (ventes: 0, ca: 0.0);
    parPlateforme[nom] = (
      ventes: actuel.ventes + 1,
      ca: actuel.ca + v.vente.prixReel,
    );
  }
  final compteurs = [
    for (final e in parPlateforme.entries)
      CompteurDac7(
        plateforme: e.key,
        nombreVentes: e.value.ventes,
        chiffreAffaires: e.value.ca,
      ),
  ]..sort((a, b) => b.progressionMax.compareTo(a.progressionMax));
  return compteurs;
}

/// Bénéfice après cotisations estimées (ventes de l'année en cours).
double beneficeApresCotisations(
  List<VenteAvecArticle> ventes,
  DateTime maintenant,
  double tauxCotisations,
) {
  var total = 0.0;
  for (final v in ventes) {
    if (v.vente.dateVente.year != maintenant.year) continue;
    total += margeApresCotisations(
      margeNette: v.margeReelle,
      prixVente: v.vente.prixReel,
      tauxCotisations: tauxCotisations,
    );
  }
  return total;
}

/// Répartition bénéfice / CA / ventes par plateforme (année en cours).
class BilanPlateforme {
  const BilanPlateforme({
    required this.plateforme,
    required this.benefice,
    required this.chiffreAffaires,
    required this.nombreVentes,
  });

  final String plateforme;
  final double benefice;
  final double chiffreAffaires;
  final int nombreVentes;
}

List<BilanPlateforme> bilanParPlateforme(
  List<VenteAvecArticle> ventes,
  DateTime maintenant,
) {
  final parPlateforme = <String, ({double benefice, double ca, int ventes})>{};
  for (final v in ventes) {
    if (v.vente.dateVente.year != maintenant.year) continue;
    final nom = v.vente.plateforme.trim().isEmpty
        ? 'Non renseignée'
        : v.vente.plateforme;
    final actuel = parPlateforme[nom] ?? (benefice: 0.0, ca: 0.0, ventes: 0);
    parPlateforme[nom] = (
      benefice: actuel.benefice + v.margeReelle,
      ca: actuel.ca + v.vente.prixReel,
      ventes: actuel.ventes + 1,
    );
  }
  return [
    for (final e in parPlateforme.entries)
      BilanPlateforme(
        plateforme: e.key,
        benefice: e.value.benefice,
        chiffreAffaires: e.value.ca,
        nombreVentes: e.value.ventes,
      ),
  ]..sort((a, b) => b.benefice.compareTo(a.benefice));
}

/// Progression vers l'objectif de bénéfice mensuel.
class ProgressionObjectif {
  const ProgressionObjectif({
    required this.objectif,
    required this.beneficeMois,
    required this.progression,
    required this.reste,
    required this.projectionFinDeMois,
  });

  final double objectif;
  final double beneficeMois;

  /// 0 à 1+ (peut dépasser 1 si l'objectif est battu).
  final double progression;

  /// Montant restant pour atteindre l'objectif (0 si atteint).
  final double reste;

  /// Projection linéaire du bénéfice en fin de mois.
  final double projectionFinDeMois;

  bool get atteint => objectif > 0 && beneficeMois >= objectif;
}

ProgressionObjectif progressionObjectif({
  required double objectif,
  required double beneficeMois,
  required DateTime maintenant,
}) {
  final joursDansLeMois = DateTime(
    maintenant.year,
    maintenant.month + 1,
    0,
  ).day;
  final projection = maintenant.day > 0
      ? beneficeMois / maintenant.day * joursDansLeMois
      : beneficeMois;
  return ProgressionObjectif(
    objectif: objectif,
    beneficeMois: beneficeMois,
    progression: objectif > 0 ? beneficeMois / objectif : 0,
    reste: objectif > beneficeMois ? objectif - beneficeMois : 0,
    projectionFinDeMois: projection,
  );
}

/// Un article dormant : actif depuis au moins 30 jours.
class ArticleDormant {
  const ArticleDormant({
    required this.article,
    required this.ageJours,
    required this.palierJours,
    required this.prixSuggere,
  });

  final Article article;
  final int ageJours;

  /// Palier atteint : 30, 60 ou 90 jours.
  final int palierJours;

  /// Baisse de prix suggérée, bornée par le prix plancher si fourni.
  /// Null sans prix visé ou si le plancher dépasse déjà le prix visé.
  final double? prixSuggere;
}

/// Résumé du stock dormant.
class ResumeDormant {
  const ResumeDormant({
    required this.articles,
    required this.capitalImmobilise,
  });

  /// Dormants triés du plus ancien au plus récent.
  final List<ArticleDormant> articles;

  /// Somme des prix d'achat des dormants.
  final double capitalImmobilise;
}

/// Palier de dormance pour un âge en jours (null si < 30 jours).
int? palierDormance(int ageJours) {
  if (ageJours >= 90) return 90;
  if (ageJours >= 60) return 60;
  if (ageJours >= 30) return 30;
  return null;
}

/// Baisse indicative selon le palier : −10 % / −15 % / −20 %.
double baisseIndicative(int palierJours) => switch (palierJours) {
  >= 90 => 0.20,
  >= 60 => 0.15,
  _ => 0.10,
};

/// Prix suggéré après baisse, jamais sous [prixPlancherArticle] si
/// calculable, jamais au-dessus du prix visé.
double? prixSuggereDormant({
  required double? prixVenteVise,
  required int palierJours,
  double? prixPlancherArticle,
}) {
  if (prixVenteVise == null || prixVenteVise <= 0) return null;
  if (prixPlancherArticle != null && prixPlancherArticle >= prixVenteVise) {
    return null;
  }
  final baisse = prixVenteVise * (1 - baisseIndicative(palierJours));
  if (prixPlancherArticle != null && baisse < prixPlancherArticle) {
    return prixPlancherArticle;
  }
  return baisse;
}

/// Articles actifs dormants (≥ 30 jours depuis l'achat).
/// [plancherParArticle] fournit le prix plancher calculable par article.
ResumeDormant stockDormant(
  List<Article> articles,
  DateTime maintenant, {
  double? Function(Article article)? plancherParArticle,
  Map<int, DateTime> reposts = const {},
}) {
  final dormants = <ArticleDormant>[];
  var capital = 0.0;
  for (final a in articles) {
    if (a.statut == StatutArticle.vendu.code) continue;
    // Un repost récent repousse l'alerte : l'âge repart du repost.
    final repost = reposts[a.id];
    final reference = (repost != null && repost.isAfter(a.dateAchat))
        ? repost
        : a.dateAchat;
    final age = maintenant.difference(reference).inDays;
    final palier = palierDormance(age);
    if (palier == null) continue;
    capital += a.prixAchat;
    dormants.add(
      ArticleDormant(
        article: a,
        ageJours: age,
        palierJours: palier,
        prixSuggere: prixSuggereDormant(
          prixVenteVise: a.prixVenteVise,
          palierJours: palier,
          prixPlancherArticle: plancherParArticle?.call(a),
        ),
      ),
    );
  }
  dormants.sort((a, b) => b.ageJours.compareTo(a.ageJours));
  return ResumeDormant(articles: dormants, capitalImmobilise: capital);
}
