import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/statistiques.dart';

/// Histogramme simple des bénéfices mensuels (CustomPaint, aucune
/// dépendance externe). Barres vertes si bénéfice positif, rouges sinon.
class GraphiqueBenefices extends StatelessWidget {
  const GraphiqueBenefices({super.key, required this.donnees});

  final List<BeneficeMensuel> donnees;

  @override
  Widget build(BuildContext context) {
    final formatMois = DateFormat('MMM', 'fr_FR');
    final couleurs = _CouleursGraphique(Theme.of(context).brightness);

    return SizedBox(
      height: 180,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeurBarre =
              (contraintes.maxWidth / donnees.length).clamp(8.0, 60.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in donnees)
                _Barre(
                  etiquette: formatMois.format(DateTime(d.annee, d.mois)),
                  montant: d.montant,
                  maximum: _maximum(),
                  largeur: largeurBarre * 0.6,
                  couleurs: couleurs,
                ),
            ],
          );
        },
      ),
    );
  }

  double _maximum() {
    var max = 0.0;
    for (final d in donnees) {
      if (d.montant.abs() > max) max = d.montant.abs();
    }
    return max == 0 ? 1 : max;
  }
}

class _CouleursGraphique {
  _CouleursGraphique(this.luminosite);

  final Brightness luminosite;

  Color get positif => AppTokens.vertSucces;
  Color get negatif => AppTokens.rougeErreur;
}

class _Barre extends StatelessWidget {
  const _Barre({
    required this.etiquette,
    required this.montant,
    required this.maximum,
    required this.largeur,
    required this.couleurs,
  });

  final String etiquette;
  final double montant;
  final double maximum;
  final double largeur;
  final _CouleursGraphique couleurs;

  @override
  Widget build(BuildContext context) {
    final formatCompact =
        NumberFormat.compactCurrency(locale: 'fr_FR', symbol: '€');
    // Hauteur proportionnelle au montant (zone utile de 120 px).
    final hauteur = (montant.abs() / maximum * 120).clamp(2.0, 120.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          formatCompact.format(montant),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppTokens.espaceXs),
        Container(
          width: largeur,
          height: hauteur,
          decoration: BoxDecoration(
            color: montant >= 0 ? couleurs.positif : couleurs.negatif,
            borderRadius: BorderRadius.circular(AppTokens.rayonS),
          ),
        ),
        const SizedBox(height: AppTokens.espaceXs),
        Text(etiquette, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
