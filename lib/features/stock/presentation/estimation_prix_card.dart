import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../calcul/domain/estimation_prix.dart';
import '../application/stock_providers.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Carte « Estimation d'après tes ventes » (étape 22, V12) dans le
/// formulaire article : prix suggéré depuis l'historique réel de
/// l'utilisateur, ou message honnête si l'historique est trop
/// mince. Aucune donnée externe.
class EstimationPrixCard extends ConsumerWidget {
  const EstimationPrixCard({
    super.key,
    required this.nom,
    required this.categorie,
    required this.onAppliquer,
    this.exclureArticleId,
  });

  final String nom;
  final String categorie;

  /// Applique le prix suggéré au champ prix de revente visé.
  final ValueChanged<double> onAppliquer;

  /// Article en cours de modification, exclu des comparables.
  final int? exclureArticleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final estimation = estimerPrixParHistorique(
      nom: nom,
      categorie: categorie,
      ventes: ventes,
      exclureArticleId: exclureArticleId,
    );

    return Card(
      key: const Key('estimation_prix'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_outlined, size: 20),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(
                    'Estimation d’après tes ventes',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            if (!estimation.suffisante)
              Text(
                'Pas assez d’historique pour estimer ce prix : '
                '${estimation.nombreComparables} vente(s) comparable(s) '
                'trouvée(s), il en faut au moins '
                '$ventesComparablesMinimum. L’estimation apparaîtra '
                'au fil de tes ventes similaires.',
                key: const Key('estimation_insuffisante'),
                style: theme.textTheme.bodySmall,
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatEuros.format(estimation.prixSuggere),
                    key: const Key('estimation_prix_suggere'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  Expanded(
                    child: Text(
                      'prix médian vendu',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  FilledButton.tonal(
                    key: const Key('estimation_appliquer'),
                    onPressed: () => onAppliquer(estimation.prixSuggere!),
                    child: const Text('Appliquer'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceXs),
              Text(
                'Fourchette observée : '
                '${_formatEuros.format(estimation.fourchetteBas)} – '
                '${_formatEuros.format(estimation.fourchetteHaut)} · '
                '${estimation.nombreComparables} '
                '${estimation.base!.libelle} · délai moyen de vente '
                '${estimation.delaiMoyenJours!.round()} j. '
                'Basé uniquement sur ton historique, indicatif.',
                key: const Key('estimation_details'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
