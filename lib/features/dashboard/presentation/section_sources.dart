import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/rentabilite_sources.dart';
import 'widgets_animes.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Section « Tes meilleures sources » du bilan (étape 19, V9) :
/// rentabilité par lieu d'achat, barres animées proportionnelles au
/// bénéfice réalisé. État vide propre.
class SectionSources extends StatelessWidget {
  const SectionSources({super.key, required this.sources});

  final List<RentabiliteSource> sources;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final beneficeMax = sources.fold<double>(
      0,
      (m, s) => s.beneficeRealise > m ? s.beneficeRealise : m,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tes meilleures sources', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        if (sources.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.espaceM),
              child: Text(
                'Renseignez le lieu d’achat de vos articles '
                '(brocante, vide-grenier, lot…) : vous verrez ici '
                'quelles sources rapportent le plus.',
              ),
            ),
          )
        else
          Card(
            key: const Key('section_sources'),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < sources.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppTokens.espaceM),
                    Row(
                      children: [
                        if (i == 0)
                          const Padding(
                            padding: EdgeInsets.only(right: AppTokens.espaceS),
                            child: Icon(
                              Icons.emoji_events_outlined,
                              color: AppTokens.dorePremium,
                              size: 20,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            sources[i].source,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${sources[i].beneficeRealise >= 0 ? '+' : ''}'
                          '${_formatEuros.format(sources[i].beneficeRealise)}',
                          key: Key('source_benefice_$i'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: sources[i].beneficeRealise >= 0
                                ? AppTokens.vertSucces
                                : AppTokens.rougeErreur,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.espaceXs),
                    JaugeAnimee(
                      progression: beneficeMax <= 0
                          ? 0
                          : (sources[i].beneficeRealise / beneficeMax)
                                .clamp(0, 1)
                                .toDouble(),
                      hauteur: 8,
                    ),
                    const SizedBox(height: AppTokens.espaceXs),
                    Text(
                      '${sources[i].articlesVendus}/'
                      '${sources[i].articlesAchetes} vendu(s) '
                      '(${(sources[i].tauxVente * 100).round()} %) · '
                      'capital investi '
                      '${_formatEuros.format(sources[i].capitalInvesti)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppTokens.espaceS),
                  Text(
                    'Bénéfice réalisé des articles vendus, par lieu '
                    'd’achat. Les lots sont rattachés à leur lieu '
                    'quand il est renseigné.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
