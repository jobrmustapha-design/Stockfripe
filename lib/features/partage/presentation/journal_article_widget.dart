import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../terrain/application/terrain_providers.dart';
import '../application/partage_providers.dart';
import '../domain/journal_article.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

IconData _icone(TypeEvenementArticle type) => switch (type) {
  TypeEvenementArticle.creation => Icons.add_circle_outline,
  TypeEvenementArticle.prixVise => Icons.price_change_outlined,
  TypeEvenementArticle.plateforme => Icons.storefront_outlined,
  TypeEvenementArticle.statut => Icons.swap_horiz_outlined,
  TypeEvenementArticle.vente => Icons.sell_outlined,
  TypeEvenementArticle.repost => Icons.refresh_outlined,
  TypeEvenementArticle.photo => Icons.photo_outlined,
  TypeEvenementArticle.modification => Icons.edit_outlined,
};

/// Journal d'un article (étape 23, V13) affiché dans la feuille
/// d'actions du stock : chronologie fusionnée des modifications et
/// des changements de prix visé (historique V11). Rien ne s'affiche
/// sans événement.
class JournalArticleWidget extends ConsumerWidget {
  const JournalArticleWidget({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evenements =
        ref.watch(journalArticleProvider)[article.id] ??
        const <EvenementArticle>[];
    final prix = ref.watch(historiquePrixProvider)[article.id] ?? const [];
    final chronologie = fusionnerJournalEtPrix(
      evenements: evenements,
      changementsPrix: prix,
      formaterPrix: (v) => v == null ? '—' : _formatEuros.format(v),
    );
    if (chronologie.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      key: const Key('journal_article'),
      padding: const EdgeInsets.fromLTRB(
        AppTokens.espaceM,
        AppTokens.espaceS,
        AppTokens.espaceM,
        AppTokens.espaceS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Journal de l’article', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppTokens.espaceS),
          for (final e in chronologie.take(8))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _icone(e.type),
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  Expanded(
                    child: Text(
                      '${e.type.libelle}'
                      '${e.detail.isEmpty ? '' : ' : ${e.detail}'}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    _formatDate.format(e.date),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
