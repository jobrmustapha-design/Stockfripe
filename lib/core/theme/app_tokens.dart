import 'package:material_ui/material_ui.dart';

/// Design tokens de StockFripe.
///
/// Source unique de vérité pour les couleurs, les espacements, les rayons,
/// la typographie et les durées. Aucune valeur visuelle « en dur » ailleurs
/// dans l'application : tout passe par ce fichier.
abstract final class AppTokens {
  AppTokens._();

  // ------------------------------------------------------------------
  // Couleurs de marque
  // ------------------------------------------------------------------

  /// Vert « marge positive », couleur principale de la marque (mode clair).
  static const Color vertMarque = Color(0xFF0F766E);

  /// Variante lumineuse du vert de marque, lisible en mode sombre.
  static const Color vertMarqueClair = Color(0xFF2DD4BF);

  /// Ambre des avertissements (ex. « les frais de plateforme changent »).
  static const Color ambreAvertissement = Color(0xFFB45309);

  /// Rouge des erreurs et des marges négatives.
  static const Color rougeErreur = Color(0xFFB91C1C);

  /// Vert des marges positives affichées en texte.
  static const Color vertSucces = Color(0xFF15803D);

  /// Fond général du mode clair.
  static const Color fondClair = Color(0xFFF8FAFC);

  /// Fond général du mode sombre.
  static const Color fondSombre = Color(0xFF0F172A);

  /// Couleur « encre » posée sur le vert de marque en mode sombre.
  static const Color encreSurMarqueSombre = Color(0xFF06201B);

  /// Pastille de l'onglet actif en mode clair (contraste ≥ 4,5 avec
  /// [vertMarque]).
  static const Color pastilleOngletActifClair = Color(0xFFE2F3EF);

  /// Pastille de l'onglet actif en mode sombre (contraste ≥ 4,5 avec
  /// [vertMarqueClair]).
  static const Color pastilleOngletActifSombre = Color(0xFF123B34);

  // ------------------------------------------------------------------
  // Espacements (multiples de 4)
  // ------------------------------------------------------------------
  static const double espaceXs = 4;
  static const double espaceS = 8;
  static const double espaceM = 16;
  static const double espaceL = 24;
  static const double espaceXl = 32;
  static const double espaceXxl = 48;

  // ------------------------------------------------------------------
  // Rayons d'angle
  // ------------------------------------------------------------------
  static const double rayonS = 8;
  static const double rayonM = 12;
  static const double rayonL = 16;

  // ------------------------------------------------------------------
  // Accessibilité
  // ------------------------------------------------------------------

  /// Taille minimale d'une cible tactile en dp (Material / WCAG : 48).
  static const double cibleTactileMin = 48;

  // ------------------------------------------------------------------
  // Typographie (tailles en sp)
  // ------------------------------------------------------------------
  static const double texteS = 12;
  static const double texteM = 14;
  static const double texteL = 16;
  static const double titreS = 20;
  static const double titreM = 24;
  static const double titreL = 32;

  // ------------------------------------------------------------------
  // Durées d'animation
  // ------------------------------------------------------------------
  static const Duration dureeRapide = Duration(milliseconds: 150);
  static const Duration dureeNormale = Duration(milliseconds: 300);
}
