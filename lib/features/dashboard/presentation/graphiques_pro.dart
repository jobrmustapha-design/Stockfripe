import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';

/// Graphiques « pro » du tableau de bord, dessinés avec `CustomPaint` :
/// aucune dépendance externe, animations finies (désactivées si
/// l'utilisateur a réduit les animations).

// ---------------------------------------------------------------------
// Mini-courbe (sparkline)
// ---------------------------------------------------------------------

/// Mini-courbe lissée avec aire dégradée, tracée de gauche à droite à
/// l'affichage. Décorative : ignorée par les lecteurs d'écran (la valeur
/// et la tendance sont lues ailleurs).
class SparklineBenefices extends StatelessWidget {
  const SparklineBenefices({
    super.key,
    required this.valeurs,
    required this.couleur,
    this.hauteur = 44,
  });

  final List<double> valeurs;
  final Color couleur;
  final double hauteur;

  @override
  Widget build(BuildContext context) {
    final reduites = MediaQuery.of(context).disableAnimations;
    Widget courbe(double progression) => CustomPaint(
      painter: _SparklinePainter(
        valeurs: valeurs,
        couleur: couleur,
        progression: progression,
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: hauteur,
        width: double.infinity,
        child: reduites
            ? courbe(1)
            : TweenAnimationBuilder<double>(
                // Rejoue le tracé quand les données changent.
                key: ValueKey<int>(Object.hashAll(valeurs)),
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, p, _) => courbe(p),
              ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.valeurs,
    required this.couleur,
    required this.progression,
  });

  final List<double> valeurs;
  final Color couleur;
  final double progression;

  @override
  void paint(Canvas canvas, Size size) {
    if (valeurs.isEmpty || size.width <= 0 || size.height <= 0) return;
    const marge = 4.0;
    final largeur = size.width - 2 * marge;
    final hauteur = size.height - 2 * marge;
    var min = valeurs.reduce(math.min);
    var max = valeurs.reduce(math.max);
    // Série plate : ligne au milieu plutôt qu'une division par zéro.
    if ((max - min).abs() < 1e-9) {
      min -= 1;
      max += 1;
    }
    final n = valeurs.length;
    final points = <Offset>[
      for (var i = 0; i < n; i++)
        Offset(
          n == 1 ? size.width / 2 : marge + largeur * i / (n - 1),
          marge + hauteur * (1 - (valeurs[i] - min) / (max - min)),
        ),
    ];

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progression, size.height));

    // Courbe lissée (Catmull-Rom converti en Bézier), points de contrôle
    // bornés pour ne jamais sortir du cadre.
    double borne(double y) => y.clamp(marge, size.height - marge).toDouble();
    final chemin = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < n - 1; i++) {
      final p0 = points[math.max(i - 1, 0)];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = points[math.min(i + 2, n - 1)];
      chemin.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        borne(p1.dy + (p2.dy - p0.dy) / 6),
        p2.dx - (p3.dx - p1.dx) / 6,
        borne(p2.dy - (p3.dy - p1.dy) / 6),
        p2.dx,
        p2.dy,
      );
    }

    if (n > 1) {
      final aire = Path.from(chemin)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      canvas.drawPath(
        aire,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              couleur.withValues(alpha: 0.30),
              couleur.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      );
      canvas.drawPath(
        chemin,
        Paint()
          ..color = couleur
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();

    if (progression > 0.98) {
      canvas.drawCircle(
        points.last,
        7,
        Paint()..color = couleur.withValues(alpha: 0.25),
      );
      canvas.drawCircle(points.last, 3.5, Paint()..color = couleur);
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter ancien) =>
      ancien.valeurs != valeurs ||
      ancien.couleur != couleur ||
      ancien.progression != progression;
}

// ---------------------------------------------------------------------
// Anneau de répartition (donut)
// ---------------------------------------------------------------------

/// Une part de l'anneau.
class TrancheDonut {
  const TrancheDonut({
    required this.libelle,
    required this.valeur,
    required this.couleur,
  });

  final String libelle;
  final double valeur;
  final Color couleur;
}

/// Garde les [maximum] plus grandes tranches et regroupe le reste dans
/// « Autres » (couleur neutre fournie par l'appelant).
List<TrancheDonut> regrouperTranches(
  List<TrancheDonut> tranches, {
  required int maximum,
  required Color couleurAutres,
}) {
  final positives = tranches.where((t) => t.valeur > 0).toList()
    ..sort((a, b) => b.valeur.compareTo(a.valeur));
  if (positives.length <= maximum) return positives;
  final gardees = positives.take(maximum - 1).toList();
  final reste = positives
      .skip(maximum - 1)
      .fold<double>(0, (total, t) => total + t.valeur);
  return [
    ...gardees,
    TrancheDonut(libelle: 'Autres', valeur: reste, couleur: couleurAutres),
  ];
}

/// Anneau animé avec total au centre et légende (nom + part en %).
/// Bascule la légende sous l'anneau sur les écrans étroits.
class DonutRepartition extends StatelessWidget {
  const DonutRepartition({
    super.key,
    required this.tranches,
    required this.titreCentre,
    required this.sousTitreCentre,
    this.taille = 132,
  });

  final List<TrancheDonut> tranches;
  final String titreCentre;
  final String sousTitreCentre;
  final double taille;

  @override
  Widget build(BuildContext context) {
    final total = tranches.fold<double>(0, (t, e) => t + e.valeur);
    if (total <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final reduites = MediaQuery.of(context).disableAnimations;

    Widget anneau(double progression) => ExcludeSemantics(
      child: SizedBox(
        width: taille,
        height: taille,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(taille),
              painter: _DonutPainter(
                tranches: tranches,
                total: total,
                progression: progression,
                couleurPiste: couleurs.surfaceHaute,
              ),
            ),
            SizedBox(
              width: taille * 0.60,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      titreCentre,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text(
                    sousTitreCentre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final anneauAnime = reduites
        ? anneau(1)
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, p, _) => anneau(p),
          );

    final legende = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final t in tranches)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.espaceXs),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: t.couleur,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(
                    t.libelle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Text(
                  '${(t.valeur / total * 100).round()} %',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, contraintes) {
        if (contraintes.maxWidth < 330) {
          return Column(
            children: [
              anneauAnime,
              const SizedBox(height: AppTokens.espaceM),
              legende,
            ],
          );
        }
        return Row(
          children: [
            anneauAnime,
            const SizedBox(width: AppTokens.espaceL),
            Expanded(child: legende),
          ],
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.tranches,
    required this.total,
    required this.progression,
    required this.couleurPiste,
  });

  final List<TrancheDonut> tranches;
  final double total;
  final double progression;
  final Color couleurPiste;

  @override
  void paint(Canvas canvas, Size size) {
    final epaisseur = size.width * 0.16;
    final rayon = (size.width - epaisseur) / 2;
    final centre = Offset(size.width / 2, size.height / 2);
    final cadre = Rect.fromCircle(center: centre, radius: rayon);

    canvas.drawCircle(
      centre,
      rayon,
      Paint()
        ..color = couleurPiste
        ..style = PaintingStyle.stroke
        ..strokeWidth = epaisseur,
    );

    const tour = 2 * math.pi;
    final ecart = tranches.length > 1 ? 0.05 : 0.0;
    final balayageTotal = tour * progression;
    var cumul = 0.0;
    for (final t in tranches) {
      final part = t.valeur / total * tour;
      final taille = math.max(part - ecart, 0.0);
      // La tranche apparaît quand l'animation atteint son début.
      final visible = math.min(math.max(balayageTotal - cumul, 0.0), taille);
      if (visible > 0) {
        canvas.drawArc(
          cadre,
          -math.pi / 2 + cumul + ecart / 2,
          visible,
          false,
          Paint()
            ..color = t.couleur
            ..style = PaintingStyle.stroke
            ..strokeWidth = epaisseur,
        );
      }
      cumul += part;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter ancien) =>
      ancien.tranches != tranches ||
      ancien.total != total ||
      ancien.progression != progression ||
      ancien.couleurPiste != couleurPiste;
}
