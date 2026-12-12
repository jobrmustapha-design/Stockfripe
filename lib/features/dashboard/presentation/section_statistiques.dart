import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../domain/stats_avancees.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatMois = DateFormat('MMMM yyyy', 'fr_FR');

/// Section « Statistiques » du bilan (étape 14, V5) : rotation,
/// délai et marge moyens, tops avec barres animées, meilleur mois.
/// État vide propre, animations réduites respectées.
class SectionStatistiques extends StatelessWidget {
  const SectionStatistiques({super.key, required this.stats});

  final StatistiquesAvancees stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Statistiques', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        if (!stats.aDesVentes)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.espaceM),
              child: Text(
                'Vos statistiques apparaîtront dès la première vente : '
                'rotation du stock, marge moyenne, meilleures '
                'catégories et plateformes.',
              ),
            ),
          )
        else
          Card(
            key: const Key('section_statistiques'),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _IndicateurStat(
                        cle: const Key('stats_rotation'),
                        titre: 'Rotation',
                        valeur:
                            '${(stats.tauxRotation * 100).round()} % vendus',
                      ),
                      _IndicateurStat(
                        cle: const Key('stats_delai'),
                        titre: 'Délai moyen',
                        valeur: stats.delaiMoyenJours == null
                            ? '—'
                            : '${stats.delaiMoyenJours!.round()} j',
                      ),
                      _IndicateurStat(
                        cle: const Key('stats_marge_moyenne'),
                        titre: 'Marge / vente',
                        valeur: stats.margeMoyenneParVente == null
                            ? '—'
                            : _formatEuros.format(stats.margeMoyenneParVente),
                      ),
                    ],
                  ),
                  if (stats.meilleurMois != null) ...[
                    const SizedBox(height: AppTokens.espaceM),
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          color: AppTokens.dorePremium,
                        ),
                        const SizedBox(width: AppTokens.espaceS),
                        Expanded(
                          child: Text(
                            'Meilleur mois : '
                            '${_formatMois.format(DateTime(stats.meilleurMois!.annee, stats.meilleurMois!.mois))} '
                            '(${_formatEuros.format(stats.meilleurMois!.montant)})',
                            key: const Key('stats_meilleur_mois'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppTokens.espaceM),
                  Text(
                    'Meilleures catégories',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  _BarresTop(lignes: stats.topCategories, prefixe: 'categorie'),
                  const SizedBox(height: AppTokens.espaceM),
                  Text(
                    'Meilleures plateformes',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  _BarresTop(
                    lignes: stats.topPlateformes,
                    prefixe: 'plateforme',
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _IndicateurStat extends StatelessWidget {
  const _IndicateurStat({
    required this.cle,
    required this.titre,
    required this.valeur,
  });

  final Key cle;
  final String titre;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valeur,
            key: cle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(titre, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Barres horizontales animées, proportionnelles au meilleur bénéfice.
class _BarresTop extends StatelessWidget {
  const _BarresTop({required this.lignes, required this.prefixe});

  final List<LigneTopStat> lignes;
  final String prefixe;

  @override
  Widget build(BuildContext context) {
    if (lignes.isEmpty) {
      return const Text('Aucune vente pour le moment.');
    }
    final maxBenefice = lignes
        .map((l) => l.benefice.abs())
        .fold<double>(0, (m, v) => v > m ? v : m);
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    final couleurs = CouleursMetier.de(context);
    return Column(
      children: [
        for (final ligne in lignes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.espaceS),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    ligne.nom,
                    key: Key(
                      prefixe == 'categorie'
                          ? 'categorie_${ligne.nom}'
                          : 'stats_${prefixe}_${ligne.nom}',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: maxBenefice == 0
                          ? 0
                          : (ligne.benefice.abs() / maxBenefice).clamp(0, 1),
                    ),
                    duration: sansAnimation
                        ? Duration.zero
                        : const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (context, valeur, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: valeur,
                        minHeight: 10,
                        color: ligne.benefice >= 0
                            ? couleurs.succes
                            : couleurs.danger,
                        backgroundColor: couleurs.succes.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Text(
                  '${ligne.benefice >= 0 ? '+' : ''}'
                  '${_formatEuros.format(ligne.benefice)}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: ligne.benefice >= 0
                        ? couleurs.succes
                        : couleurs.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
