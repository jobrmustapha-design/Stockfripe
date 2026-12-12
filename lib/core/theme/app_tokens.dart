import 'package:material_ui/material_ui.dart';

/// Design tokens de StockFripe — identité « design pro » (étape 18, v2.0).
///
/// Source unique de vérité pour les couleurs, les espacements, les rayons,
/// la typographie et les durées. Aucune valeur visuelle « en dur » ailleurs
/// dans l'application : tout passe par ce fichier.
///
/// Identité : bleu nuit profond + bleu royal + accent cyan, esprit fintech
/// premium. Le logo (étiquette de prix, monogramme S, flèche de marge
/// montante) vit dans `assets/icon/app_icon.svg` / `.png`.
abstract final class AppTokens {
  AppTokens._();

  // ------------------------------------------------------------------
  // Couleurs de marque
  // ------------------------------------------------------------------

  /// Bleu nuit profond : fond du logo, dégradés héros, encre de marque.
  static const Color foretProfond = Color(0xFF0A1F44);

  /// Bleu royal soutenu : fin du dégradé de marque.
  static const Color emeraude = Color(0xFF1565D8);

  /// Bleu principal (mode clair). Contraste avec le blanc : 7,7.
  static const Color vertMarque = Color(0xFF0B57D0);

  /// Bleu lumineux, lisible en mode sombre.
  static const Color vertMarqueClair = Color(0xFF7FB3FF);

  /// Accent cyan : flèche du logo, chiffres positifs sur fond bleu nuit.
  static const Color limeAccent = Color(0xFF22D3EE);

  /// Doré discret, réservé au paywall Premium.
  static const Color dorePremium = Color(0xFFD9B45B);

  /// Crème de l'étiquette du logo, texte sur dégradé bleu nuit.
  static const Color creme = Color(0xFFF5F9FF);

  /// Ambre des avertissements (ex. « les frais de plateforme changent »).
  static const Color ambreAvertissement = Color(0xFFB45309);

  /// Rouge des erreurs et des marges négatives.
  static const Color rougeErreur = Color(0xFFB91C1C);

  /// Rouge clair des marges négatives sur fond bleu nuit / mode sombre.
  static const Color rougeClair = Color(0xFFF87171);

  /// Rouge des tendances négatives posées sur les pastilles sombres de la
  /// carte héros (contraste ≥ 6,2 sur la pastille, même au bout indigo
  /// du dégradé).
  static const Color rougeSurHeros = Color(0xFFFCA5A5);

  /// Vert des marges positives affichées en texte.
  static const Color vertSucces = Color(0xFF15803D);

  /// Fond général du mode clair (blanc cassé bleuté).
  static const Color fondClair = Color(0xFFF2F6FC);

  /// Fond général du mode sombre (bleu nuit quasi noir).
  static const Color fondSombre = Color(0xFF050D1D);

  /// Surface des cartes en mode sombre.
  static const Color surfaceSombre = Color(0xFF0B1B33);

  /// Encre principale du mode clair.
  static const Color encreClaire = Color(0xFF0A1B33);

  /// Encre principale du mode sombre.
  static const Color encreSombre = Color(0xFFE8F1FE);

  /// Couleur « encre » posée sur le bleu de marque en mode sombre.
  static const Color encreSurMarqueSombre = Color(0xFF041E42);

  /// Pastille de l'onglet actif en mode clair (contraste ≥ 4,5 avec
  /// [vertMarque] : mesuré 6,6).
  static const Color pastilleOngletActifClair = Color(0xFFDCEBFF);

  /// Pastille de l'onglet actif en mode sombre (contraste ≥ 4,5 avec
  /// [vertMarqueClair] : mesuré 6,4).
  static const Color pastilleOngletActifSombre = Color(0xFF12315E);

  /// Dégradé de marque des cartes héros (Bilan, résultat du Calcul,
  /// paywall) : bleu nuit → bleu royal, en diagonale.
  static const LinearGradient degradeMarque = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [foretProfond, emeraude],
  );

  /// Bleu nuit quasi noir des fonds héros et du splash.
  static const Color nuitProfonde = Color(0xFF04122B);

  /// Cyan électrique, point lumineux des dégradés signature.
  static const Color cyanElectrique = Color(0xFF38E1FF);

  /// Violet discret de transition dans le dégradé signature (reste
  /// dans la famille bleue choisie par l'utilisateur).
  static const Color indigoTransition = Color(0xFF3B5BFF);

  /// Surface teintée bleu nuit (cartes héros secondaires, mode sombre).
  static const Color surfaceNuit = Color(0xFF0E2145);

  /// Surface teintée claire (zones mises en avant, mode clair).
  static const Color surfaceTeinteeClaire = Color(0xFFE3EEFD);

  /// Dégradé signature 3 arrêts : nuit → royal → cyan. Héros du
  /// dashboard, splash, onboarding, paywall.
  static const LinearGradient degradeSignature = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [nuitProfonde, foretProfond, emeraude, indigoTransition],
    stops: [0, 0.42, 0.78, 1],
  );

  /// Dégradé Premium : nuit + doré, réservé à l'abonnement.
  static const LinearGradient degradePremium = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [nuitProfonde, Color(0xFF1B2A52), Color(0xFF6B5518)],
  );

  /// Halo cyan des héros (lueur douce derrière les chiffres clés).
  static const RadialGradient haloCyan = RadialGradient(
    colors: [Color(0x5538E1FF), Color(0x0038E1FF)],
  );

  /// Ombre signature des cartes héros (bleu nuit teintée, jamais grise).
  static List<BoxShadow> ombreHero = [
    BoxShadow(
      color: foretProfond.withValues(alpha: 0.28),
      blurRadius: 28,
      offset: const Offset(0, 14),
    ),
  ];

  /// Ombre douce des cartes standard.
  static List<BoxShadow> ombreCarte(bool sombre) => [
    BoxShadow(
      color: foretProfond.withValues(alpha: sombre ? 0.35 : 0.08),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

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
  static const Duration dureeLente = Duration(milliseconds: 550);

  /// Courbe signature des micro-interactions (sortie douce, léger
  /// dépassement maîtrisé).
  static const Curve courbeSignature = Curves.easeOutCubic;
}
