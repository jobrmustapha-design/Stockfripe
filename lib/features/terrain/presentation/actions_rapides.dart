import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../abonnement/application/gating.dart';
import '../../stock/application/stock_providers.dart';

/// Actions rapides (étape 21, V11) : rangée de tuiles signature sur
/// l'écran Calcul pour les gestes terrain les plus fréquents.
/// Le plafond gratuit est respecté pour le nouvel article (gating
/// existant), l'annonce vise le dernier article actif.
class ActionsRapides extends ConsumerWidget {
  const ActionsRapides({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(tousArticlesProvider).value ?? const <Article>[];
    final actifs = [
      for (final a in articles)
        if (a.statut != StatutArticle.vendu.code) a,
    ]..sort((a, b) => b.id.compareTo(a.id));
    final dernier = actifs.firstOrNull;

    final actions =
        <({Key cle, IconData icone, String libelle, VoidCallback onTap})>[
          (
            cle: const Key('action_rapide_article'),
            icone: Icons.add_box_outlined,
            libelle: 'Nouvel article',
            onTap: () => allerAjouterArticle(context, ref),
          ),
          (
            cle: const Key('action_rapide_brocante'),
            icone: Icons.storefront_outlined,
            libelle: 'Mode brocante',
            onTap: () => context.go('/brocante'),
          ),
          (
            cle: const Key('action_rapide_caisse'),
            icone: Icons.point_of_sale_outlined,
            libelle: 'Caisse brocante',
            onTap: () => context.go('/caisse'),
          ),
          (
            cle: const Key('action_rapide_lot'),
            icone: Icons.inventory_2_outlined,
            libelle: 'Acheter un lot',
            onTap: () => context.go('/stock/lot'),
          ),
          (
            cle: const Key('action_rapide_depense'),
            icone: Icons.receipt_long_outlined,
            libelle: 'Ajouter une dépense',
            onTap: () => context.go('/depenses'),
          ),
          (
            cle: const Key('action_rapide_annonce'),
            icone: Icons.campaign_outlined,
            libelle: 'Créer une annonce',
            onTap: () {
              if (dernier == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Ajoutez d’abord un article pour créer son annonce.',
                    ),
                  ),
                );
              } else {
                context.go('/stock/${dernier.id}/annonce');
              }
            },
          ),
          (
            cle: const Key('action_rapide_soldes'),
            icone: Icons.local_offer_outlined,
            libelle: 'Soldes',
            onTap: () => context.go('/soldes'),
          ),
          (
            cle: const Key('action_rapide_inventaire'),
            icone: Icons.fact_check_outlined,
            libelle: 'Inventaire',
            onTap: () => context.go('/inventaire'),
          ),
        ];

    return Column(
      key: const Key('actions_rapides'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppTokens.espaceS),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: actions.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppTokens.espaceS),
            itemBuilder: (context, i) {
              final action = actions[i];
              final theme = Theme.of(context);
              return SizedBox(
                width: 104,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    key: action.cle,
                    borderRadius: BorderRadius.circular(AppTokens.rayonL),
                    onTap: action.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.espaceS),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            action.icone,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(height: AppTokens.espaceXs),
                          Text(
                            action.libelle,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
