import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../stock/application/reposts_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../domain/journal_activite.dart';

IconData _iconeEvenement(TypeEvenement type) {
  return switch (type) {
    TypeEvenement.articleAjoute => Icons.add_box_outlined,
    TypeEvenement.vente => Icons.sell_outlined,
    TypeEvenement.repost => Icons.refresh_outlined,
    TypeEvenement.lotCree => Icons.inventory_2_outlined,
  };
}

/// Écran « Activité » (étape 17, V8) : journal dérivé des données
/// réelles (ajouts, ventes, reposts, lots), regroupé par jour.
/// Aucune table nouvelle : tout se recalcule depuis l'existant.
class ActivitePage extends ConsumerWidget {
  const ActivitePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final reposts = ref.watch(repostsProvider);
    final groupes = regrouperParJour(
      construireJournal(articles: articles, ventes: ventes, reposts: reposts),
      maintenant: DateTime.now(),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Activité'),
      ),
      body: SafeArea(
        child: groupes.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceL),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const IconeEtatVide(Icons.history_outlined),
                      const SizedBox(height: AppTokens.espaceM),
                      Text(
                        'Aucune activité pour le moment',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      const Text(
                        'Ajoutez un article ou marquez une vente : '
                        'votre journal se remplira ici.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : ListView(
                key: const Key('journal_activite'),
                padding: const EdgeInsets.all(AppTokens.espaceM),
                children: [
                  for (final groupe in groupes) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppTokens.espaceS,
                        bottom: AppTokens.espaceS,
                      ),
                      child: Text(
                        groupe.libelle,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < groupe.evenements.length;
                            i++
                          ) ...[
                            if (i > 0) const Divider(height: 1),
                            ListTile(
                              key: Key(
                                'activite_${groupe.evenements[i].type.name}_$i'
                                '_${groupe.jour.toIso8601String()}',
                              ),
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTokens.pastilleOngletActifClair,
                                child: Icon(
                                  _iconeEvenement(groupe.evenements[i].type),
                                  color: AppTokens.vertMarque,
                                  size: 20,
                                ),
                              ),
                              title: Text(groupe.evenements[i].titre),
                              subtitle: Text(groupe.evenements[i].detail),
                              trailing: groupe.evenements[i].route == null
                                  ? null
                                  : const Icon(Icons.chevron_right),
                              onTap: groupe.evenements[i].route == null
                                  ? null
                                  : () =>
                                        context.go(groupe.evenements[i].route!),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                  ],
                ],
              ),
      ),
    );
  }
}
