import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/comparateur_periodes.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatPourcent = NumberFormat('+0.0;-0.0;0.0', 'fr_FR');

/// Section « Comparer » du bilan (étape 22, V12) : ce mois vs mois
/// précédent, cette année vs année précédente, deltas colorés.
class SectionComparateur extends StatefulWidget {
  const SectionComparateur({super.key, required this.comparaisons});

  final ComparaisonsPeriodes comparaisons;

  @override
  State<SectionComparateur> createState() => _SectionComparateurState();
}

class _SectionComparateurState extends State<SectionComparateur> {
  bool _vueAnnee = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comparaison = _vueAnnee
        ? widget.comparaisons.annee
        : widget.comparaisons.mois;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Comparer les périodes',
                style: theme.textTheme.titleSmall,
              ),
            ),
            SegmentedButton<bool>(
              key: const Key('comparateur_bascule'),
              segments: const [
                ButtonSegment(value: false, label: Text('Mois')),
                ButtonSegment(value: true, label: Text('Année')),
              ],
              selected: {_vueAnnee},
              onSelectionChanged: (choix) =>
                  setState(() => _vueAnnee = choix.first),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          key: const Key('section_comparateur'),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _vueAnnee
                      ? 'Année en cours vs année précédente '
                            '(année en cours encore partielle)'
                      : 'Ce mois vs mois précédent',
                  key: const Key('comparateur_libelle'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: AppTokens.espaceS),
                _LigneComparaison(
                  cle: const Key('comparateur_ca'),
                  libelle: 'Chiffre d’affaires',
                  valeurCourante: _formatEuros.format(
                    comparaison.courante.chiffreAffaires,
                  ),
                  ecart: comparaison.ecartChiffreAffaires,
                  formatEcart: (e) => _formatEuros.format(e),
                ),
                _LigneComparaison(
                  cle: const Key('comparateur_benefice'),
                  libelle: 'Bénéfice des ventes',
                  valeurCourante: _formatEuros.format(
                    comparaison.courante.benefice,
                  ),
                  ecart: comparaison.ecartBenefice,
                  formatEcart: (e) => _formatEuros.format(e),
                ),
                _LigneComparaison(
                  cle: const Key('comparateur_net_reel'),
                  libelle: 'Bénéfice net réel',
                  valeurCourante: _formatEuros.format(
                    comparaison.courante.beneficeNetReel,
                  ),
                  ecart: comparaison.ecartNetReel,
                  formatEcart: (e) => _formatEuros.format(e),
                ),
                _LigneComparaison(
                  cle: const Key('comparateur_ventes'),
                  libelle: 'Articles vendus',
                  valeurCourante: '${comparaison.courante.nombreVentes}',
                  ecart: comparaison.ecartVentes,
                  formatEcart: (e) => '${e.round()}',
                ),
                _LigneComparaison(
                  cle: const Key('comparateur_panier'),
                  libelle: 'Panier moyen',
                  valeurCourante: _formatEuros.format(
                    comparaison.courante.panierMoyen,
                  ),
                  ecart: comparaison.ecartPanierMoyen,
                  formatEcart: (e) => _formatEuros.format(e),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LigneComparaison extends StatelessWidget {
  const _LigneComparaison({
    required this.cle,
    required this.libelle,
    required this.valeurCourante,
    required this.ecart,
    required this.formatEcart,
  });

  final Key cle;
  final String libelle;
  final String valeurCourante;
  final EcartPeriode ecart;
  final String Function(double ecart) formatEcart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = ecart.positif
        ? AppTokens.vertSucces
        : ecart.negatif
        ? AppTokens.rougeErreur
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final icone = ecart.positif
        ? Icons.arrow_upward
        : ecart.negatif
        ? Icons.arrow_downward
        : Icons.remove;
    final signe = ecart.positif ? '+' : '';
    final pourcentage = ecart.pourcentage == null
        ? 'nouveau'
        : '${_formatPourcent.format(ecart.pourcentage)} %';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.espaceXs),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: theme.textTheme.bodyMedium)),
          Text(
            valeurCourante,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppTokens.espaceS),
          Icon(icone, size: 16, color: couleur),
          const SizedBox(width: 2),
          Text(
            '$signe${formatEcart(ecart.ecart)} ($pourcentage)',
            key: cle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: couleur,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
