import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/statistiques.dart';

/// Histogramme animé des bénéfices mensuels (étape 12, V3).
///
/// Barres qui grandissent à l'affichage (désactivé si animations
/// réduites), mois courant en lime, tap sur une barre pour voir le
/// détail du mois. Aucune dépendance externe.
class GraphiqueBenefices extends StatefulWidget {
  const GraphiqueBenefices({super.key, required this.donnees});

  final List<BeneficeMensuel> donnees;

  @override
  State<GraphiqueBenefices> createState() => _GraphiqueBeneficesState();
}

class _GraphiqueBeneficesState extends State<GraphiqueBenefices> {
  int? _selection;

  double get _maximum {
    var max = 0.0;
    for (final d in widget.donnees) {
      if (d.montant.abs() > max) max = d.montant.abs();
    }
    return max == 0 ? 1 : max;
  }

  @override
  Widget build(BuildContext context) {
    final formatMois = DateFormat('MMM', 'fr_FR');
    final formatMoisLong = DateFormat('MMMM yyyy', 'fr_FR');
    final formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final reduites = MediaQuery.of(context).disableAnimations;
    final selection = _selection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: LayoutBuilder(
            builder: (context, contraintes) {
              final largeurBarre =
                  (contraintes.maxWidth / widget.donnees.length)
                      .clamp(8.0, 60.0);
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < widget.donnees.length; i++)
                    _Barre(
                      etiquette: formatMois.format(
                        DateTime(
                          widget.donnees[i].annee,
                          widget.donnees[i].mois,
                        ),
                      ),
                      montant: widget.donnees[i].montant,
                      maximum: _maximum,
                      largeur: largeurBarre * 0.6,
                      estMoisCourant: i == widget.donnees.length - 1,
                      estSelectionnee: selection == i,
                      animationsReduites: reduites,
                      delai: i,
                      onTap: () => setState(
                        () => _selection = selection == i ? null : i,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (selection != null && selection < widget.donnees.length) ...[
          const SizedBox(height: AppTokens.espaceS),
          Text(
            '${formatMoisLong.format(DateTime(widget.donnees[selection].annee, widget.donnees[selection].mois))} : '
            'bénéfice de ${formatEuros.format(widget.donnees[selection].montant)}',
            key: const Key('graphique_detail_mois'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

class _Barre extends StatelessWidget {
  const _Barre({
    required this.etiquette,
    required this.montant,
    required this.maximum,
    required this.largeur,
    required this.estMoisCourant,
    required this.estSelectionnee,
    required this.animationsReduites,
    required this.delai,
    required this.onTap,
  });

  final String etiquette;
  final double montant;
  final double maximum;
  final double largeur;
  final bool estMoisCourant;
  final bool estSelectionnee;
  final bool animationsReduites;
  final int delai;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final formatCompact =
        NumberFormat.compactCurrency(locale: 'fr_FR', symbol: '€');
    final hauteurCible = (montant.abs() / maximum * 120).clamp(2.0, 120.0);
    final couleur = montant < 0
        ? AppTokens.rougeErreur
        : estMoisCourant
            ? AppTokens.limeAccent
            : AppTokens.vertSucces;

    Widget barre(double hauteur) => Container(
          width: largeur,
          height: hauteur,
          decoration: BoxDecoration(
            color: couleur,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTokens.rayonS),
            ),
            border: estSelectionnee
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 2,
                  )
                : null,
          ),
        );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            formatCompact.format(montant),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight:
                      estSelectionnee ? FontWeight.w800 : FontWeight.w400,
                ),
          ),
          const SizedBox(height: AppTokens.espaceXs),
          if (animationsReduites)
            barre(hauteurCible)
          else
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: hauteurCible),
              duration: const Duration(milliseconds: 800),
              curve: Interval(
                (delai * 0.07).clamp(0.0, 0.5),
                1,
                curve: Curves.easeOutCubic,
              ),
              builder: (context, h, _) => barre(h < 2 ? 2 : h),
            ),
          const SizedBox(height: AppTokens.espaceXs),
          Text(
            etiquette,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight:
                      estMoisCourant ? FontWeight.w800 : FontWeight.w400,
                ),
          ),
        ],
      ),
    );
  }
}
