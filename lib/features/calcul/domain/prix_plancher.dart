import 'calcul_marge.dart';

/// Cotisations, prix plancher et simulateur d'offre (étape 10, V1-1/V1-2).
///
/// Estimations indicatives uniquement : ce n'est pas un conseil fiscal.
/// Les taux sont modifiables par l'utilisateur (voir Réglages).

/// Statuts de cotisations proposés dans les réglages.
enum StatutCotisations {
  particulier('Particulier (occasionnel)', 0),
  microBic('Micro-entreprise — vente (micro-BIC)', 0.123),
  personnalise('Taux personnalisé', 0.123);

  const StatutCotisations(this.libelle, this.tauxDefaut);

  final String libelle;

  /// Taux par défaut appliqué au chiffre d'affaires (0,123 = 12,3 %).
  final double tauxDefaut;

  static StatutCotisations depuisNom(String? nom) =>
      StatutCotisations.values.firstWhere(
        (s) => s.name == nom,
        orElse: () => StatutCotisations.microBic,
      );
}

/// Cotisations estimées sur un prix de vente (base = chiffre d'affaires).
double cotisationsEstimees(double prixVente, double tauxCotisations) =>
    prixVente > 0 ? prixVente * tauxCotisations : 0;

/// Marge nette après cotisations estimées.
double margeApresCotisations({
  required double margeNette,
  required double prixVente,
  required double tauxCotisations,
}) =>
    margeNette - cotisationsEstimees(prixVente, tauxCotisations);

/// Cible de marge : soit un montant en euros, soit un pourcentage du
/// prix de vente (0,30 = 30 %).
class CibleMarge {
  const CibleMarge.montant(this.montant) : pourcentage = null;
  const CibleMarge.pourcentage(this.pourcentage) : montant = null;

  final double? montant;
  final double? pourcentage;

  /// Marge cible en euros pour un prix de vente donné.
  double enEuros(double prixVente) =>
      montant ?? prixVente * (pourcentage ?? 0);
}

/// Prix de vente minimum pour atteindre la marge cible après frais de
/// plateforme et cotisations. Null si impossible (taux cumulés ≥ 100 %).
double? prixPlancher({
  required double prixAchat,
  required double fraisEnvoi,
  required double autresFrais,
  required ProfilFrais profil,
  required double tauxCotisations,
  required CibleMarge cible,
}) {
  final denominateur = 1 -
      profil.pourcentage -
      tauxCotisations -
      (cible.pourcentage ?? 0);
  if (denominateur <= 0) return null;
  final numerateur = prixAchat +
      profil.fixe +
      fraisEnvoi +
      autresFrais +
      (cible.montant ?? 0);
  final prix = numerateur / denominateur;
  return prix < 0 ? 0 : prix;
}

/// Prix d'achat maximum pour atteindre la marge cible au prix de vente
/// visé, après frais de plateforme et cotisations. Peut être négatif
/// (même gratuit, l'article ne serait pas rentable à ce prix de vente).
double prixAchatMaximum({
  required double prixVenteVise,
  required double fraisEnvoi,
  required double autresFrais,
  required ProfilFrais profil,
  required double tauxCotisations,
  required CibleMarge cible,
}) {
  final fraisPlateforme =
      prixVenteVise * profil.pourcentage + profil.fixe;
  return prixVenteVise -
      fraisPlateforme -
      fraisEnvoi -
      autresFrais -
      cotisationsEstimees(prixVenteVise, tauxCotisations) -
      cible.enEuros(prixVenteVise);
}

/// Résultat du simulateur d'offre reçue.
class ResultatOffre {
  const ResultatOffre({
    required this.margeNette,
    required this.margeApresCotisations,
    required this.cibleAtteinte,
    required this.contreProposition,
  });

  final double margeNette;
  final double margeApresCotisations;

  /// Vrai si l'offre atteint la marge cible (après cotisations).
  final bool cibleAtteinte;

  /// Prix à contre-proposer pour atteindre la cible (prix plancher).
  final double? contreProposition;
}

/// Simule une offre d'achat reçue d'un acheteur.
ResultatOffre simulerOffre({
  required double offre,
  required double prixAchat,
  required double fraisEnvoi,
  required double autresFrais,
  required ProfilFrais profil,
  required double tauxCotisations,
  required CibleMarge cible,
}) {
  final resultat = calculerMarge(
    EntreeCalcul(
      prixAchat: prixAchat,
      prixVente: offre,
      fraisEnvoi: fraisEnvoi,
      autresFrais: autresFrais,
      profil: profil,
    ),
  );
  final apres = margeApresCotisations(
    margeNette: resultat.margeNette,
    prixVente: offre,
    tauxCotisations: tauxCotisations,
  );
  return ResultatOffre(
    margeNette: resultat.margeNette,
    margeApresCotisations: apres,
    cibleAtteinte: apres >= cible.enEuros(offre),
    contreProposition: prixPlancher(
      prixAchat: prixAchat,
      fraisEnvoi: fraisEnvoi,
      autresFrais: autresFrais,
      profil: profil,
      tauxCotisations: tauxCotisations,
      cible: cible,
    ),
  );
}
