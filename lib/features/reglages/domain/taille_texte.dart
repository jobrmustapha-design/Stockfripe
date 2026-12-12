/// Taille du texte (étape 20, V10) : accessibilité.
///
/// Quatre réglages persistés, appliqués via un `TextScaler` borné
/// dans l'application : le facteur choisi multiplie le réglage
/// système, sans jamais descendre sous un plancher lisible ni
/// dépasser un plafond qui casserait les mises en page.
library;

/// Réglages de taille de texte proposés dans Réglages.
enum TailleTexte {
  compacte('Compacte', 0.9),
  standard('Standard', 1),
  grande('Grande', 1.15),
  tresGrande('Très grande', 1.3);

  const TailleTexte(this.libelle, this.facteur);

  /// Libellé affiché en français.
  final String libelle;

  /// Facteur multiplicatif appliqué au réglage système.
  final double facteur;

  /// Lecture tolérante d'une valeur persistée : inconnue ou absente
  /// = [standard].
  static TailleTexte depuisNom(String? nom) => TailleTexte.values.firstWhere(
    (t) => t.name == nom,
    orElse: () => TailleTexte.standard,
  );
}

/// Bornes du facteur final (système × réglage) : jamais illisible,
/// jamais destructeur pour les écrans.
const facteurTexteMin = 0.8;
const facteurTexteMax = 1.6;

/// Facteur final borné à appliquer au texte.
double facteurTexteBorne({
  required double facteurSysteme,
  required TailleTexte taille,
}) {
  final produit = facteurSysteme * taille.facteur;
  return produit.clamp(facteurTexteMin, facteurTexteMax).toDouble();
}
