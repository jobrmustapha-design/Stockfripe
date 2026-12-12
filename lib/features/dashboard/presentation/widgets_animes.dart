import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';

/// Widgets animés du tableau de bord (étape 12, V3).
///
/// Animations implicites uniquement (TweenAnimationBuilder) : aucun
/// contrôleur à disposer, aucun rebuild en boucle. Si l'utilisateur a
/// réduit les animations (MediaQuery.disableAnimations), tout s'affiche
/// directement dans l'état final.

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatPourcent = NumberFormat('0.0', 'fr_FR');

bool _animationsReduites(BuildContext context) =>
    MediaQuery.of(context).disableAnimations;

/// Compteur monétaire animé, format français. La clé et le texte final
/// sont ceux attendus par les tests existants.
class CompteurEurosAnime extends StatelessWidget {
  const CompteurEurosAnime({
    super.key,
    required this.valeur,
    required this.cleTexte,
    this.style,
  });

  final double valeur;
  final Key cleTexte;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (_animationsReduites(context)) {
      return Text(_formatEuros.format(valeur), key: cleTexte, style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valeur),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(_formatEuros.format(v), key: cleTexte, style: style),
    );
  }
}

/// Compteur de pourcentage animé : une fraction (0,423) s'affiche
/// « 42,3 % ». Anime depuis la valeur précédente quand elle change.
class CompteurPourcentAnime extends StatelessWidget {
  const CompteurPourcentAnime({
    super.key,
    required this.valeur,
    required this.cleTexte,
    this.style,
  });

  final double valeur;
  final Key cleTexte;
  final TextStyle? style;

  static String formater(double fraction) =>
      '${_formatPourcent.format(fraction * 100)} %';

  @override
  Widget build(BuildContext context) {
    if (_animationsReduites(context)) {
      return Text(formater(valeur), key: cleTexte, style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valeur),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(formater(v), key: cleTexte, style: style),
    );
  }
}

/// Compteur entier animé (articles vendus, score…).
class CompteurEntierAnime extends StatelessWidget {
  const CompteurEntierAnime({
    super.key,
    required this.valeur,
    required this.cleTexte,
    this.suffixe = '',
    this.style,
  });

  final int valeur;
  final Key cleTexte;
  final String suffixe;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (_animationsReduites(context)) {
      return Text('$valeur$suffixe', key: cleTexte, style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valeur.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text('${v.round()}$suffixe', key: cleTexte, style: style),
    );
  }
}

/// Jauge de progression animée (objectif, DAC7, usage gratuit).
class JaugeAnimee extends StatelessWidget {
  const JaugeAnimee({
    super.key,
    required this.progression,
    this.couleur,
    this.hauteur = 10,
  });

  /// 0 à 1 (bornée à l'affichage).
  final double progression;
  final Color? couleur;
  final double hauteur;

  @override
  Widget build(BuildContext context) {
    final cible = progression.clamp(0.0, 1.0).toDouble();
    if (_animationsReduites(context)) {
      return LinearProgressIndicator(
        value: cible,
        minHeight: hauteur,
        borderRadius: BorderRadius.circular(AppTokens.rayonS),
        color: couleur,
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: cible),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: hauteur,
        borderRadius: BorderRadius.circular(AppTokens.rayonS),
        color: couleur,
      ),
    );
  }
}

/// Anneau de progression animé avec pourcentage au centre
/// (objectif mensuel, score de santé).
class AnneauAnime extends StatelessWidget {
  const AnneauAnime({
    super.key,
    required this.progression,
    required this.texteCentre,
    this.taille = 92,
    this.couleur,
  });

  final double progression;
  final String texteCentre;
  final double taille;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cible = progression.clamp(0.0, 1.0).toDouble();
    final couleurAnneau = couleur ?? theme.colorScheme.primary;
    Widget anneau(double v) => SizedBox(
      width: taille,
      height: taille,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: taille,
            height: taille,
            child: CircularProgressIndicator(
              value: v,
              strokeWidth: 9,
              strokeCap: StrokeCap.round,
              color: couleurAnneau,
              backgroundColor: theme.colorScheme.onSurface.withValues(
                alpha: 0.10,
              ),
            ),
          ),
          Text(
            texteCentre,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    if (_animationsReduites(context)) return anneau(cible);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: cible),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => anneau(v),
    );
  }
}

/// Entrée en fondu + léger glissement, échelonnée par [index].
class ApparitionEchelonnee extends StatelessWidget {
  const ApparitionEchelonnee({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (_animationsReduites(context)) return child;
    final debut = (index * 0.08).clamp(0.0, 0.6);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Interval(debut, 1, curve: Curves.easeOutCubic),
      builder: (context, v, enfant) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - v)),
          child: enfant,
        ),
      ),
      child: child,
    );
  }
}
