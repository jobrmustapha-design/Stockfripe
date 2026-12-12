import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Composants signature du design pro v2.0 (étape 18) : cartes héros,
/// états vides illustrés, squelettes de chargement, apparitions
/// échelonnées et titres de section. Tout est dessiné en widgets /
/// CustomPaint, aucune image externe, animations désactivables.

/// Carte héros signature : dégradé nuit → royal → indigo, halo cyan,
/// ombre teintée bleu nuit. Base du dashboard, du calcul et du paywall.
class CarteHero extends StatelessWidget {
  const CarteHero({
    super.key,
    required this.child,
    this.premium = false,
    this.padding = const EdgeInsets.all(AppTokens.espaceL),
  });

  final Widget child;

  /// Variante dorée réservée à l'abonnement Premium.
  final bool premium;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: premium
            ? AppTokens.degradePremium
            : AppTokens.degradeSignature,
        borderRadius: BorderRadius.circular(AppTokens.rayonXl),
        boxShadow: AppTokens.ombreHero,
        border: Border.all(
          color: (premium ? AppTokens.dorePremium : AppTokens.cyanElectrique)
              .withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rayonXl),
        child: Stack(
          children: [
            const Positioned(top: -70, right: -50, child: _Halo(taille: 190)),
            const Positioned(bottom: -90, left: -60, child: _Halo(taille: 170)),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.taille});

  final double taille;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: taille,
        height: taille,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTokens.haloCyan,
        ),
      ),
    );
  }
}

/// Titre de section : libellé fort + trait d'accent cyan + action
/// optionnelle à droite. Hiérarchie constante sur tous les écrans.
class TitreSection extends StatelessWidget {
  const TitreSection({
    super.key,
    required this.titre,
    this.action,
    this.sousTitre,
  });

  final String titre;
  final Widget? action;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppTokens.espaceL,
        bottom: AppTokens.espaceS,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTokens.cyanElectrique, AppTokens.emeraude],
              ),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: AppTokens.espaceS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 18),
                ),
                if (sousTitre != null)
                  Text(
                    sousTitre!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// État vide illustré : composition graphique originale (anneaux,
/// étiquette de prix stylisée, icône centrale) + message + action
/// claire. Remplace les écrans vides plats.
class EtatVideIllustre extends StatelessWidget {
  const EtatVideIllustre({
    super.key,
    required this.icone,
    required this.titre,
    required this.message,
    this.actionLibelle,
    this.onAction,
  });

  final IconData icone;
  final String titre;
  final String message;
  final String? actionLibelle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              image: true,
              label: 'Illustration : $titre',
              child: SizedBox(
                width: 168,
                height: 168,
                child: CustomPaint(
                  painter: _PeintreEtatVide(
                    sombre: sombre,
                    primaire: theme.colorScheme.primary,
                  ),
                  child: Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        gradient: AppTokens.degradeSignature,
                        borderRadius: BorderRadius.circular(AppTokens.rayonXl),
                        boxShadow: AppTokens.ombreHero,
                      ),
                      child: Icon(icone, size: 42, color: AppTokens.creme),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceL),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLibelle != null && onAction != null) ...[
              const SizedBox(height: AppTokens.espaceL),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLibelle!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PeintreEtatVide extends CustomPainter {
  const _PeintreEtatVide({required this.sombre, required this.primaire});

  final bool sombre;
  final Color primaire;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    // Anneaux concentriques teintés, esprit radar / étiquette.
    for (var i = 0; i < 3; i++) {
      final rayon = 52.0 + i * 24;
      final peinture = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = primaire.withValues(
          alpha: sombre ? 0.30 - i * 0.08 : 0.22 - i * 0.05,
        );
      canvas.drawCircle(centre, rayon, peinture);
    }
    // Points orbitaux cyan / doré.
    final points = <(Offset, Color, double)>[
      (centre + const Offset(64, -52), AppTokens.cyanElectrique, 5),
      (centre + const Offset(-72, 34), AppTokens.dorePremium, 4),
      (centre + const Offset(40, 70), primaire, 3.5),
      (centre + const Offset(-48, -66), AppTokens.cyanElectrique, 3),
    ];
    for (final (position, couleur, rayon) in points) {
      canvas.drawCircle(position, rayon, Paint()..color = couleur);
    }
    // Arc de marge montante, signature du logo.
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppTokens.cyanElectrique.withValues(alpha: 0.85);
    final chemin = Path()
      ..moveTo(centre.dx - 58, centre.dy + 58)
      ..quadraticBezierTo(
        centre.dx - 10,
        centre.dy + 66,
        centre.dx + 18,
        centre.dy + 40,
      )
      ..quadraticBezierTo(
        centre.dx + 42,
        centre.dy + 20,
        centre.dx + 62,
        centre.dy + 22,
      );
    canvas.drawPath(chemin, arc);
  }

  @override
  bool shouldRepaint(_PeintreEtatVide ancien) =>
      ancien.sombre != sombre || ancien.primaire != primaire;
}

/// Squelette de chargement maison (shimmer sans package) : blocs
/// arrondis qui pulsent doucement. Statique si animations désactivées.
class SqueletteChargement extends StatefulWidget {
  const SqueletteChargement({
    super.key,
    this.lignes = 4,
    this.hauteurLigne = 72,
  });

  final int lignes;
  final double hauteurLigne;

  @override
  State<SqueletteChargement> createState() => _SqueletteChargementState();
}

class _SqueletteChargementState extends State<SqueletteChargement>
    with SingleTickerProviderStateMixin {
  AnimationController? _controleur;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    if (!sansAnimation && _controleur == null) {
      _controleur = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controleur?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget bloc(double largeurFraction, double hauteur) {
      return FractionallySizedBox(
        widthFactor: largeurFraction,
        alignment: Alignment.centerLeft,
        child: Container(
          height: hauteur,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppTokens.rayonM),
          ),
        ),
      );
    }

    final contenu = Semantics(
      label: 'Chargement en cours',
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bloc(0.55, 26),
            const SizedBox(height: AppTokens.espaceM),
            for (var i = 0; i < widget.lignes; i++) ...[
              bloc(1, widget.hauteurLigne),
              const SizedBox(height: AppTokens.espaceS),
            ],
          ],
        ),
      ),
    );

    final controleur = _controleur;
    if (controleur == null) return contenu;
    return AnimatedBuilder(
      animation: controleur,
      builder: (context, enfant) =>
          Opacity(opacity: 0.55 + 0.45 * controleur.value, child: enfant),
      child: contenu,
    );
  }
}

/// Apparition échelonnée : fondu + léger glissement vers le haut,
/// décalée selon [index]. Instantanée si animations désactivées.
class ApparitionDouce extends StatelessWidget {
  const ApparitionDouce({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delai = (index.clamp(0, 8) * 60).clamp(0, 480);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delai),
      curve: Interval(
        delai / (420 + delai),
        1,
        curve: AppTokens.courbeSignature,
      ),
      builder: (context, valeur, enfant) => Opacity(
        opacity: valeur.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - valeur)),
          child: enfant,
        ),
      ),
      child: child,
    );
  }
}

/// Pastille de tendance : flèche + pourcentage, verte si positive,
/// rouge si négative, neutre si stable. Chiffres tabulaires.
class PastilleTendance extends StatelessWidget {
  const PastilleTendance({super.key, required this.pourcentage});

  /// Variation en pourcentage (ex. 12,5 pour +12,5 %).
  final double pourcentage;

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    final positif = pourcentage > 0.05;
    final negatif = pourcentage < -0.05;
    final couleur = positif
        ? (sombre ? const Color(0xFF4ADE80) : AppTokens.vertSucces)
        : negatif
        ? (sombre ? AppTokens.rougeClair : AppTokens.rougeErreur)
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final signe = positif ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.espaceS,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: sombre ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positif
                ? Icons.trending_up
                : negatif
                ? Icons.trending_down
                : Icons.trending_flat,
            size: 15,
            color: couleur,
          ),
          const SizedBox(width: 3),
          Text(
            '$signe${pourcentage.toStringAsFixed(1).replaceAll('.', ',')} %',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: AppTokens.texteS,
              fontWeight: FontWeight.w800,
              color: couleur,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
