import 'package:material_ui/material_ui.dart';

/// Design tokens de StockFripe — identité « version pro » (étape 9).
///
/// Source unique de vérité pour les couleurs, les espacements, les rayons,
/// la typographie et les durées. Aucune valeur visuelle « en dur » ailleurs
/// dans l'application : tout passe par ce fichier.
///
/// Identité : vert forêt profond + émeraude + accent lime, esprit fintech
/// premium. Le logo (étiquette de prix, monogramme S, flèche de marge
/// montante) vit dans `assets/icon/app_icon.svg` / `.png`.
abstract final class AppTokens {
  AppTokens._();

  // ------------------------------------------------------------------
  // Couleurs de marque
  // ------------------------------------------------------------------

  /// Vert forêt profond : fond du logo, dégradés héros, encre de marque.
  static const Color foretProfond = Color(0xFF042C22);

  /// Émeraude soutenue : fin du dégradé de marque.
  static const Color emeraude = Color(0xFF0A6948);

  /// Émeraude principale (mode clair). Contraste avec le blanc : 7,7.
  static const Color vertMarque = Color(0xFF065F46);

  /// Émeraude lumineuse, lisible en mode sombre.
  static const Color vertMarqueClair = Color(0xFF34D399);

  /// Accent lime : flèche du logo, chiffres positifs sur fond forêt.
  static const Color limeAccent = Color(0xFFA3E635);

  /// Doré discret, réservé au paywall Premium.
  static const Color dorePremium = Color(0xFFD9B45B);

  /// Crème de l'étiquette du logo, texte sur dégradé forêt.
  static const Color creme = Color(0xFFF8FAF4);

  /// Ambre des avertissements (ex. « les frais de plateforme changent »).
  static const Color ambreAvertissement = Color(0xFFB45309);

  /// Rouge des erreurs et des marges négatives.
  static const Color rougeErreur = Color(0xFFB91C1C);

  /// Rouge clair des marges négatives sur fond forêt / mode sombre.
  static const Color rougeClair = Color(0xFFF87171);

  /// Vert des marges positives affichées en texte.
  static const Color vertSucces = Color(0xFF15803D);

  /// Fond général du mode clair (blanc cassé verdâtre).
  static const Color fondClair = Color(0xFFF4F7F4);

  /// Fond général du mode sombre (forêt quasi noir).
  static const Color fondSombre = Color(0xFF071410);

  /// Surface des cartes en mode sombre.
  static const Color surfaceSombre = Color(0xFF0E211B);

  /// Encre principale du mode clair.
  static const Color encreClaire = Color(0xFF0B1F18);

  /// Encre principale du mode sombre.
  static const Color encreSombre = Color(0xFFEAF5EE);

  /// Couleur « encre » posée sur le vert de marque en mode sombre.
  static const Color encreSurMarqueSombre = Color(0xFF04241B);

  /// Pastille de l'onglet actif en mode clair (contraste ≥ 4,5 avec
  /// [vertMarque] : mesuré 6,6).
  static const Color pastilleOngletActifClair = Color(0xFFDFF3E4);

  /// Pastille de l'onglet actif en mode sombre (contraste ≥ 4,5 avec
  /// [vertMarqueClair] : mesuré 6,4).
  static const Color pastilleOngletActifSombre = Color(0xFF0B3D2E);

  /// Dégradé de marque des cartes héros (Bilan, résultat du Calcul,
  /// paywall) : forêt profond → émeraude, en diagonale.
  static const LinearGradient degradeMarque = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [foretProfond, emeraude],
  );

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
  static const double rayonM = 14;
  static const double rayonL = 20;
  static const double rayonXl = 28;

  // ------------------------------------------------------------------
  // Accessibilité
  // ------------------------------------------------------------------

  /// Taille minimale d'une cible tactile en dp (Material / WCAG : 48).
  static const double cibleTactileMin = 48;

  /// Hauteur des boutons pleins « pro ».
  static const double hauteurBouton = 52;

  // ------------------------------------------------------------------
  // Typographie (tailles en sp)
  // ------------------------------------------------------------------
  static const double texteS = 12;
  static const double texteM = 14;
  static const double texteL = 16;
  static const double titreS = 20;
  static const double titreM = 24;
  static const double titreL = 34;

  // ------------------------------------------------------------------
  // Durées d'animation
  // ------------------------------------------------------------------
  static const Duration dureeRapide = Duration(milliseconds: 150);
  static const Duration dureeNormale = Duration(milliseconds: 300);
}
