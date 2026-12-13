/// Repère visuel de la marge, pour décider vite en magasin.
///
/// Ce n'est pas un conseil : les seuils sont des repères courants de la
/// revente d'occasion, volontairement simples et affichés avec le chiffre.
library;

/// Seuil (en % du prix de vente) à partir duquel la marge est « correcte ».
const double seuilMargeCorrectePourcent = 15;

/// Seuil (en % du prix de vente) à partir duquel la marge est « bonne ».
const double seuilMargeBonnePourcent = 30;

/// Appréciation de la marge.
enum VerdictMarge {
  perte('À perte'),
  faible('Marge faible'),
  correcte('Marge correcte'),
  bonne('Bonne marge');

  const VerdictMarge(this.libelle);

  /// Texte affiché (toujours accompagné d'une icône : la couleur seule ne
  /// suffit pas à comprendre).
  final String libelle;
}

/// Verdict d'une marge nette [margeNette] (en €) et de son pourcentage du
/// prix de vente [margePourcent] (null si le prix de vente est nul).
VerdictMarge verdictMarge({
  required double margeNette,
  required double? margePourcent,
}) {
  if (margeNette < 0) return VerdictMarge.perte;
  final pourcent = margePourcent ?? 0;
  if (pourcent >= seuilMargeBonnePourcent) return VerdictMarge.bonne;
  if (pourcent >= seuilMargeCorrectePourcent) return VerdictMarge.correcte;
  return VerdictMarge.faible;
}
