import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../partage/application/partage_providers.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../partage/domain/journal_article.dart';
import '../../terrain/application/terrain_providers.dart';
import '../../terrain/domain/historique_prix.dart';
import '../application/reposts_provider.dart';
import '../application/stock_providers.dart';
import '../domain/plan_baisses.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Plan de baisse » (étape 24, V14) : articles dormants
/// 30 j et + avec baisse suggérée par ancienneté, sélection
/// multiple, aperçu prix + marge, application en lot confirmée.
/// Les articles baissés il y a moins de 14 jours sont écartés.
class PlanBaissesPage extends ConsumerStatefulWidget {
  const PlanBaissesPage({super.key});

  @override
  ConsumerState<PlanBaissesPage> createState() => _PlanBaissesPageState();
}

class _PlanBaissesPageState extends ConsumerState<PlanBaissesPage> {
  /// Sélection explicite ; null = tout est sélectionné par défaut.
  Set<int>? _selection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final lignes = construirePlanBaisses(
      articles: articles,
      maintenant: DateTime.now(),
      reposts: ref.watch(repostsProvider),
      historiquePrix: ref.watch(historiquePrixProvider),
      profilsFrais: ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut,
      campagnes: ref.watch(campagnesSoldesProvider),
    );
    final selection = _selection ?? {for (final l in lignes) l.article.id};
    final choisies = [
      for (final l in lignes)
        if (selection.contains(l.article.id)) l,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/stock'),
        ),
        title: const TitreMarque('Plan de baisse'),
      ),
      body: SafeArea(
        child: lignes.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(AppTokens.espaceM),
                child: EtatVideIllustre(
                  key: Key('plan_baisses_vide'),
                  icone: Icons.trending_down,
                  titre: 'Aucune baisse à proposer',
                  message:
                      'Aucun article dormant de 30 jours et plus avec '
                      'un prix visé, ou tous ont déjà été baissés il y '
                      'a moins de 14 jours. Beau travail !',
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: Text(
                      'Baisse suggérée selon l’ancienneté : −10 % à '
                      '30 jours, −15 % à 60 jours, −20 % à 90 jours. '
                      'Décochez ceux que vous ne voulez pas baisser.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.espaceM,
                      ),
                      itemCount: lignes.length,
                      itemBuilder: (context, i) {
                        final l = lignes[i];
                        return Card(
                          child: CheckboxListTile(
                            key: Key('plan_baisse_${l.article.id}'),
                            value: selection.contains(l.article.id),
                            onChanged: (v) => setState(() {
                              final nouvelle = {...selection};
                              if (v ?? false) {
                                nouvelle.add(l.article.id);
                              } else {
                                nouvelle.remove(l.article.id);
                              }
                              _selection = nouvelle;
                            }),
                            title: Text(l.article.nom),
                            subtitle: Text(
                              'Dormant ${l.ageJours} j · '
                              '${_formatEuros.format(l.prixActuel)} → '
                              '${_formatEuros.format(l.prixSuggere)} '
                              '(−${l.baissePourcent.toStringAsFixed(0)} %) · '
                              'marge estimée '
                              '${_formatEuros.format(l.margeEstimee)}',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('plan_baisses_appliquer'),
                        onPressed: choisies.isEmpty
                            ? null
                            : () => _confirmerEtAppliquer(context, choisies),
                        icon: const Icon(Icons.trending_down),
                        label: Text('Appliquer ${choisies.length} baisse(s)'),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _confirmerEtAppliquer(
    BuildContext context,
    List<LignePlanBaisse> choisies,
  ) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appliquer ces baisses ?'),
        content: Text(
          '${choisies.length} prix visé(s) seront baissés :\n'
          '${choisies.map((l) => '• ${l.article.nom} : ${_formatEuros.format(l.prixActuel)} → ${_formatEuros.format(l.prixSuggere)}').join('\n')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('plan_baisses_confirmer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !context.mounted) return;

    final base = ref.read(baseDeDonneesProvider);
    for (final l in choisies) {
      await base.modifierArticle(
        l.article
            .toCompanion(true)
            .copyWith(prixVenteVise: Value(l.prixSuggere)),
      );
      await ref
          .read(historiquePrixProvider.notifier)
          .enregistrer(
            articleId: l.article.id,
            ancienPrix: l.prixActuel,
            nouveauPrix: l.prixSuggere,
            source: SourceChangementPrix.baisseDormant,
          );
      await ref
          .read(journalArticleProvider.notifier)
          .enregistrer(
            articleId: l.article.id,
            type: TypeEvenementArticle.prixVise,
            detail:
                'Baisse en lot (plan dormants ${l.palierJours} j) : '
                '${_formatEuros.format(l.prixActuel)} → '
                '${_formatEuros.format(l.prixSuggere)}',
          );
    }
    if (context.mounted) {
      setState(() => _selection = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${choisies.length} baisse(s) appliquée(s).')),
      );
    }
  }
}
