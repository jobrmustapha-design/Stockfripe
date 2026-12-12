import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../application/terrain_providers.dart';
import '../domain/historique_prix.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

String _prix(double? valeur) =>
    valeur == null ? '—' : _formatEuros.format(valeur);

/// Mini-historique des prix visés d'un article (étape 21, V11),
/// affiché dans la feuille d'actions du stock : derniers changements
/// + variation totale. Rien ne s'affiche sans historique.
class HistoriquePrixArticle extends ConsumerWidget {
  const HistoriquePrixArticle({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entrees =
        ref.watch(historiquePrixProvider)[article.id] ??
        const <ChangementPrix>[];
    if (entrees.isEmpty) return const SizedBox.shrink();
    final variation = variationTotalePourcent(entrees, article.prixVenteVise);
    final theme = Theme.of(context);

    return Padding(
      key: const Key('historique_prix'),
      padding: const EdgeInsets.fromLTRB(
        AppTokens.espaceM,
        AppTokens.espaceS,
        AppTokens.espaceM,
        AppTokens.espaceS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppTokens.espaceS),
              Text(
                'Historique du prix visé',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (variation != null) ...[
                const SizedBox(width: AppTokens.espaceS),
                Text(
                  '${variation >= 0 ? '+' : ''}'
                  '${variation.toStringAsFixed(1).replaceAll('.', ',')} % '
                  'au total',
                  key: const Key('historique_prix_variation'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: variation <= 0
                        ? AppTokens.vertSucces
                        : AppTokens.ambreAvertissement,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppTokens.espaceXs),
          for (final e in entrees.take(5))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${_formatDate.format(e.date)} · ${_prix(e.ancienPrix)} '
                '→ ${_prix(e.nouveauPrix)} · ${e.source.libelle}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          if (entrees.length > 5)
            Text(
              '… et ${entrees.length - 5} changement'
              '${entrees.length - 5 > 1 ? 's' : ''} plus ancien'
              '${entrees.length - 5 > 1 ? 's' : ''}',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
