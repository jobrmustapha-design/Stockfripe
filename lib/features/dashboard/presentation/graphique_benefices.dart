import 'dart:math' as math;

// intl définit sa propre TextDirection : on la masque pour garder celle de
// Flutter (TextDirection.ltr).
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../domain/statistiques.dart';

/// Histogramme animé des bénéfices mensuels (refonte « pro »).
///
/// Axe vertical gradué, ligne de moyenne en pointillés, barres arrondies
/// qui poussent à l'affichage (désactivé si animations réduites), mois
/// courant mis en avant, pertes sous la ligne zéro. Un appui sur un mois
/// affiche son détail. Dessiné avec `CustomPaint`, sans dépendance externe.
class GraphiqueBenefices extends StatefulWidget {
  const GraphiqueBenefices({super.key, required this.donnees});

  final List<BeneficeMensuel> donnees;

  @override
  State<GraphiqueBenefices> createState() => _GraphiqueBeneficesState();
}

class _GraphiqueBeneficesState extends State<GraphiqueBenefices> {
  static const double _hauteur = 216;
  static const double _margeGauche = 48;
  static const double _margeDroite = 4;

  int? _selection;

  void _selectionner(double x, double largeur) {
    final n = widget.donnees.length;
    if (n == 0) return;
    final zone = largeur - _margeGauche - _margeDroite;
    final index = ((x - _margeGauche) / (zone / n)).floor();
    setState(() {
      if (index < 0 || index >= n || index == _selection) {
        _selection = null;
      } else {
        _selection = index;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final donnees = widget.donnees;
    if (donnees.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final reduites = MediaQuery.of(context).disableAnimations;
    final echelleTexte = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final formatMois = DateFormat('MMM', 'fr_FR');
    final formatMoisLong = DateFormat('MMMM yyyy', 'fr_FR');
    final formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final formatCompact = NumberFormat.compactCurrency(
      locale: 'fr_FR',
      symbol: '€',
    );

    final etiquettes = [
      for (final d in donnees) formatMois.format(DateTime(d.annee, d.mois)),
    ];
    final moyenne =
        donnees.fold<double>(0, (t, d) => t + d.montant) / donnees.length;
    final selection = _selection;
    final resume =
        'Bénéfices mensuels : ${[for (var i = 0; i < donnees.length; i++) '${etiquettes[i]} ${formatEuros.format(donnees[i].montant)}'].join(', ')}.';

    final styleTexte =
        (theme.textTheme.bodySmall ??
                const TextStyle(fontSize: AppTokens.texteS))
            .copyWith(
              fontSize: 11,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: resume,
          child: ExcludeSemantics(
            child: SizedBox(
              height: _hauteur,
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  final largeur = contraintes.maxWidth;
                  Widget dessin(double progression) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _selectionner(d.localPosition.dx, largeur),
                    child: CustomPaint(
                      size: Size(largeur, _hauteur),
                      painter: _BarresPainter(
                        montants: [for (final d in donnees) d.montant],
                        etiquettes: etiquettes,
                        moyenne: moyenne,
                        selection: selection,
                        progression: progression,
                        margeGauche: _margeGauche,
                        margeDroite: _margeDroite,
                        formatCompact: formatCompact,
                        styleTexte: styleTexte,
                        echelleTexte: echelleTexte,
                        couleurBarre: theme.colorScheme.primary,
                        couleurDanger: couleurs.danger,
                        couleurTexte: theme.colorScheme.onSurface,
                        couleurGrille: couleurs.contourDoux,
                        couleurSelection: couleurs.surfaceHaute,
                      ),
                    ),
                  );
                  if (reduites) return dessin(1);
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, p, _) => dessin(p),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.espaceS),
        Wrap(
          spacing: AppTokens.espaceM,
          runSpacing: AppTokens.espaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Legende(
              marqueur: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              texte: 'Bénéfice mensuel',
            ),
            _Legende(
              marqueur: _TraitPointille(
                couleur: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              texte: 'Moyenne : ${formatEuros.format(moyenne)} / mois',
            ),
          ],
        ),
        if (selection != null && selection < donnees.length) ...[
          const SizedBox(height: AppTokens.espaceS),
          Text(
            '${formatMoisLong.format(DateTime(donnees[selection].annee, donnees[selection].mois))} : '
            'bénéfice de ${formatEuros.format(donnees[selection].montant)}',
            key: const Key('graphique_detail_mois'),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _Legende extends StatelessWidget {
  const _Legende({required this.marqueur, required this.texte});

  final Widget marqueur;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        marqueur,
        const SizedBox(width: AppTokens.espaceS),
        Flexible(
          child: Text(texte, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _TraitPointille extends StatelessWidget {
  const _TraitPointille({required this.couleur});

  final Color couleur;

  @override
  Widget build(BuildContext context) {
    Widget point() => Container(width: 4, height: 2, color: couleur);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        point(),
        const SizedBox(width: 2),
        point(),
        const SizedBox(width: 2),
        point(),
      ],
    );
  }
}

class _BarresPainter extends CustomPainter {
  _BarresPainter({
    required this.montants,
    required this.etiquettes,
    required this.moyenne,
    required this.selection,
    required this.progression,
    required this.margeGauche,
    required this.margeDroite,
    required this.formatCompact,
    required this.styleTexte,
    required this.echelleTexte,
    required this.couleurBarre,
    required this.couleurDanger,
    required this.couleurTexte,
    required this.couleurGrille,
    required this.couleurSelection,
  });

  final List<double> montants;
  final List<String> etiquettes;
  final double moyenne;
  final int? selection;
  final double progression;
  final double margeGauche;
  final double margeDroite;
  final NumberFormat formatCompact;
  final TextStyle styleTexte;
  final TextScaler echelleTexte;
  final Color couleurBarre;
  final Color couleurDanger;
  final Color couleurTexte;
  final Color couleurGrille;
  final Color couleurSelection;

  TextPainter _mesurer(String texte, TextStyle style, {double max = 90}) {
    return TextPainter(
      text: TextSpan(text: texte, style: style),
      textDirection: TextDirection.ltr,
      textScaler: echelleTexte,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: max);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = montants.length;
    if (n == 0) return;
    const haut = 22.0;
    const bas = 24.0;
    final zone = Rect.fromLTRB(
      margeGauche,
      haut,
      size.width - margeDroite,
      size.height - bas,
    );

    // Échelle : toujours la ligne zéro, pertes comprises.
    var vMin = math.min(0.0, montants.reduce(math.min));
    var vMax = math.max(0.0, montants.reduce(math.max));
    if (vMax - vMin < 1e-9) vMax = vMin + 1;
    vMax += (vMax - vMin) * 0.06;
    if (vMin < 0) vMin -= (vMax - vMin) * 0.06;
    double y(double v) =>
        zone.bottom - (v - vMin) / (vMax - vMin) * zone.height;
    final y0 = y(0);

    // Grille et graduations.
    final graduations = vMin < 0 ? [vMax, 0.0, vMin] : [vMax, vMax / 2, 0.0];
    final traitGrille = Paint()
      ..color = couleurGrille
      ..strokeWidth = 1;
    for (final g in graduations) {
      final yg = y(g);
      canvas.drawLine(
        Offset(zone.left, yg),
        Offset(zone.right, yg),
        traitGrille,
      );
      final tp = _mesurer(
        formatCompact.format(g),
        styleTexte,
        max: margeGauche - 6,
      );
      tp.paint(canvas, Offset(margeGauche - 6 - tp.width, yg - tp.height / 2));
    }
    canvas.drawLine(
      Offset(zone.left, y0),
      Offset(zone.right, y0),
      Paint()
        ..color = couleurTexte.withValues(alpha: 0.35)
        ..strokeWidth = 1.2,
    );

    final fente = zone.width / n;
    final largeurBarre = math.min(fente * 0.52, 34.0);
    final decalage = n > 1 ? 0.5 / (n - 1) : 0.0;

    // Colonne du mois sélectionné.
    if (selection != null && selection! >= 0 && selection! < n) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            zone.left + fente * selection! + 2,
            zone.top - 4,
            zone.left + fente * (selection! + 1) - 2,
            zone.bottom,
          ),
          const Radius.circular(AppTokens.rayonS),
        ),
        Paint()..color = couleurSelection,
      );
    }

    for (var i = 0; i < n; i++) {
      final v = montants[i];
      final centre = zone.left + fente * (i + 0.5);
      final estCourant = i == n - 1;
      final estSelectionne = selection == i;
      final avance = selection != null && !estSelectionne;

      // Pousse de la barre, échelonnée de gauche à droite.
      final t = Curves.easeOutCubic.transform(
        ((progression - i * decalage) / 0.5).clamp(0.0, 1.0).toDouble(),
      );
      final extremite = y0 + (y(v) - y0) * t;
      final haute = math.min(y0, extremite);
      final basse = math.max(y0, extremite);
      final hauteurBarre = math.max(basse - haute, 2.0);
      final rayon = math.min(hauteurBarre / 2, 8.0);
      final rect = Rect.fromLTRB(
        centre - largeurBarre / 2,
        v >= 0 ? y0 - hauteurBarre : y0,
        centre + largeurBarre / 2,
        v >= 0 ? y0 : y0 + hauteurBarre,
      );

      final base = v < 0 ? couleurDanger : couleurBarre;
      final opacite = estCourant || estSelectionne
          ? 1.0
          : avance
          ? 0.45
          : 0.72;
      canvas.drawRRect(
        v >= 0
            ? RRect.fromRectAndCorners(
                rect,
                topLeft: Radius.circular(rayon),
                topRight: Radius.circular(rayon),
              )
            : RRect.fromRectAndCorners(
                rect,
                bottomLeft: Radius.circular(rayon),
                bottomRight: Radius.circular(rayon),
              ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: v >= 0
                ? [
                    base.withValues(alpha: opacite),
                    base.withValues(alpha: opacite * 0.78),
                  ]
                : [
                    base.withValues(alpha: opacite * 0.78),
                    base.withValues(alpha: opacite),
                  ],
          ).createShader(rect),
      );

      // Montant : au-dessus d'un bénéfice, sous une perte.
      if (t > 0.85) {
        final tp = _mesurer(
          formatCompact.format(v),
          styleTexte.copyWith(
            fontWeight: estCourant || estSelectionne
                ? FontWeight.w800
                : FontWeight.w600,
            color: couleurTexte.withValues(alpha: avance ? 0.55 : 0.9),
          ),
          max: fente + 8,
        );
        final x = (centre - tp.width / 2)
            .clamp(0.0, size.width - tp.width)
            .toDouble();
        final yTexte = v >= 0 ? rect.top - tp.height - 2 : rect.bottom + 2;
        tp.paint(canvas, Offset(x, yTexte));
      }

      // Étiquette du mois.
      final etiquette = _mesurer(
        etiquettes[i],
        styleTexte.copyWith(
          fontWeight: estCourant ? FontWeight.w800 : FontWeight.w500,
          color: couleurTexte.withValues(alpha: estCourant ? 0.95 : 0.72),
        ),
        max: fente,
      );
      etiquette.paint(
        canvas,
        Offset(centre - etiquette.width / 2, zone.bottom + 6),
      );
    }

    // Ligne de moyenne en pointillés, par-dessus les barres.
    final ym = y(moyenne);
    final pointille = Paint()
      ..color = couleurTexte.withValues(alpha: 0.55)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = zone.left; x < zone.right; x += 9) {
      canvas.drawLine(
        Offset(x, ym),
        Offset(math.min(x + 5, zone.right), ym),
        pointille,
      );
    }
  }

  @override
  bool shouldRepaint(_BarresPainter ancien) =>
      ancien.montants != montants ||
      ancien.selection != selection ||
      ancien.progression != progression ||
      ancien.moyenne != moyenne ||
      ancien.couleurBarre != couleurBarre ||
      ancien.couleurTexte != couleurTexte ||
      ancien.couleurGrille != couleurGrille ||
      ancien.styleTexte != styleTexte ||
      ancien.echelleTexte != echelleTexte;
}
