import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Couleurs « métier » qui changent avec la luminosité du thème :
/// valeur positive, valeur négative, avertissement, contour discret,
/// surface surélevée et palette des graphiques.
///
/// Les anciennes constantes uniques (vert 15803D, ambre B45309…) ne
/// passent pas le contraste AA sur les surfaces sombres ; les variantes
/// claires ci-dessous le passent dans les deux thèmes (vérifié par test).
class CouleursMetier {
  const CouleursMetier({
    required this.succes,
    required this.danger,
    required this.alerte,
    required this.contourDoux,
    required this.surfaceHaute,
    required this.palette,
  });

  /// Valeurs positives (bénéfice, hausse).
  final Color succes;

  /// Valeurs négatives (perte, baisse).
  final Color danger;

  /// Avertissements (seuils approchés, stock dormant).
  final Color alerte;

  /// Contour discret des cartes et des séparateurs.
  final Color contourDoux;

  /// Surface surélevée : fond de pastille, piste de jauge.
  final Color surfaceHaute;

  /// Couleurs distinctes pour les séries de graphiques.
  final List<Color> palette;

  static const Color _succesSombre = Color(0xFF4ADE80);
  static const Color _alerteSombre = Color(0xFFFBBF24);

  static const List<Color> _paletteClair = [
    Color(0xFF0B57D0),
    Color(0xFF0E7490),
    Color(0xFF6D28D9),
    Color(0xFFB45309),
    Color(0xFF047857),
    Color(0xFFBE185D),
  ];

  static const List<Color> _paletteSombre = [
    Color(0xFF7FB3FF),
    Color(0xFF22D3EE),
    Color(0xFFA78BFA),
    Color(0xFFFBBF24),
    Color(0xFF34D399),
    Color(0xFFF472B6),
  ];

  /// Couleurs correspondant au thème courant (surfaces lues dans le
  /// `ColorScheme`, donc cohérentes avec la nuance de bleu choisie).
  static CouleursMetier de(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    return CouleursMetier(
      succes: sombre ? _succesSombre : AppTokens.vertSucces,
      danger: sombre ? AppTokens.rougeClair : AppTokens.rougeErreur,
      alerte: sombre ? _alerteSombre : AppTokens.ambreAvertissement,
      contourDoux: theme.colorScheme.outlineVariant,
      surfaceHaute: theme.colorScheme.surfaceContainerHighest,
      palette: sombre ? _paletteSombre : _paletteClair,
    );
  }
}
