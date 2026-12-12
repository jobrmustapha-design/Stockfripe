import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../dashboard/presentation/widgets_animes.dart';
import '../../stock/application/stock_providers.dart';
import '../application/abonnement_providers.dart';
import '../domain/abonnement.dart';

/// Écran « Gérer mon abonnement » (étape 12, V3) : plan actuel, usage
/// du plafond gratuit, comparatif, restauration et gestion/annulation
/// via les stores officiels. Prix toujours lus du fournisseur.
class GestionAbonnementPage extends ConsumerWidget {
  const GestionAbonnementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final premium = ref.watch(premiumProvider).value ?? false;
    final details = ref.watch(detailsAbonnementProvider).value;
    final actifs = ref.watch(nombreArticlesActifsProvider);
    final usage = usageAbonnement(premium: premium, articlesActifs: actifs);
    final formatDate = DateFormat('d MMMM yyyy', 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Mon abonnement'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ProduitAbonnement>>(
          future: ref.read(serviceAbonnementProvider).produits(),
          builder: (context, snapshot) {
            final produits = snapshot.data ?? const <ProduitAbonnement>[];
            ProduitAbonnement? produitActuel;
            for (final p in produits) {
              if (p.id == details?.produitId) produitActuel = p;
            }
            final lignesProduits = produits
                .map(
                  (p) =>
                      '${p.titre} : ${p.prixFormate} / ${p.periode}'
                      '${p.essaiJours > 0 ? ' (essai ${p.essaiJours} jours)' : ''}',
                )
                .join('\n');
            return ListView(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTokens.degradeMarque,
                    borderRadius: BorderRadius.circular(AppTokens.rayonL),
                  ),
                  padding: const EdgeInsets.all(AppTokens.espaceL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            premium
                                ? Icons.workspace_premium
                                : Icons.lock_open_outlined,
                            color: premium
                                ? AppTokens.dorePremium
                                : AppTokens.limeAccent,
                            size: 32,
                          ),
                          const SizedBox(width: AppTokens.espaceM),
                          Expanded(
                            child: Text(
                              premium ? 'Premium actif' : 'Version gratuite',
                              key: const Key('gestion_plan_actuel'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppTokens.creme,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      Text(
                        premium
                            ? [
                                if (produitActuel != null)
                                  '${produitActuel.titre} · '
                                      '${produitActuel.prixFormate} / '
                                      '${produitActuel.periode}',
                                if (details?.enEssai ?? false)
                                  'Essai gratuit en cours',
                                if (details?.dateDebut != null)
                                  'Depuis le ${formatDate.format(details!.dateDebut!)}',
                                if (details?.dateRenouvellement != null)
                                  'Renouvellement le '
                                      '${formatDate.format(details!.dateRenouvellement!)}',
                                'Articles illimités',
                              ].join('\n')
                            : 'Jusqu’à $plafondArticlesGratuits articles '
                                  'actifs, toutes les fonctions de gestion '
                                  'incluses.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTokens.creme.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Text('Votre usage', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppTokens.espaceS),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: premium
                        ? Text(
                            '$actifs article(s) actif(s) · illimité en '
                            'Premium',
                            key: const Key('gestion_usage'),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$actifs / $plafondArticlesGratuits '
                                'articles actifs',
                                key: const Key('gestion_usage'),
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppTokens.espaceS),
                              JaugeAnimee(
                                progression: usage.progression,
                                couleur: usage.plafondAtteint || usage.approche
                                    ? AppTokens.ambreAvertissement
                                    : null,
                              ),
                              const SizedBox(height: AppTokens.espaceS),
                              Text(
                                usage.plafondAtteint
                                    ? 'Plafond atteint : passez à Premium '
                                          'pour ajouter d’autres articles, '
                                          'ou vendez/archivez du stock.'
                                    : 'Il vous reste '
                                          '${usage.placesRestantes} place(s) '
                                          'en version gratuite.',
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Text('Gratuit ou Premium ?', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppTokens.espaceS),
                Card(
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.check_circle_outline),
                        title: Text('Version gratuite'),
                        subtitle: Text(
                          'Calcul de marge, stock, ventes, bilan animé, '
                          'insights, lots, brocante, photos, import/export '
                          'et sauvegarde — jusqu’à '
                          '$plafondArticlesGratuits articles actifs.',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.workspace_premium_outlined,
                          color: AppTokens.dorePremium,
                        ),
                        title: const Text('Premium'),
                        subtitle: Text(
                          'Articles illimités et sans publicité, pour '
                          'les stocks qui grandissent.'
                          '${lignesProduits.isEmpty ? '' : '\n$lignesProduits'}',
                        ),
                        isThreeLine: produits.isNotEmpty,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                FilledButton.icon(
                  key: const Key('gestion_passer_premium'),
                  onPressed: () => context.go('/abonnement'),
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: Text(premium ? 'Changer de plan' : 'Passer à Premium'),
                ),
                const SizedBox(height: AppTokens.espaceS),
                OutlinedButton.icon(
                  key: const Key('gestion_restaurer'),
                  onPressed: () async {
                    final service = ref.read(serviceAbonnementProvider);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await service.restaurer();
                      ref.invalidate(detailsAbonnementProvider);
                      final premium = await service.estPremium();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            premium
                                ? 'Achats restaurés.'
                                : 'Aucun achat à restaurer.',
                          ),
                        ),
                      );
                    } catch (_) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'La restauration a échoué. Vérifiez votre '
                            'connexion et réessayez.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.restore_outlined),
                  label: const Text('Restaurer mes achats'),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Text('Gérer ou annuler', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppTokens.espaceS),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        key: const Key('gestion_store_apple'),
                        leading: const Icon(Icons.apple),
                        title: const Text('Abonnements App Store (Apple)'),
                        subtitle: const Text(
                          'Gérer, changer ou annuler sur iPhone/iPad',
                        ),
                        trailing: const Icon(Icons.open_in_new),
                        onTap: () =>
                            launchUrl(Uri.parse(urlGestionAbonnementApple)),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const Key('gestion_store_google'),
                        leading: const Icon(Icons.shop_outlined),
                        title: const Text('Abonnements Google Play'),
                        subtitle: const Text(
                          'Gérer, changer ou annuler sur Android',
                        ),
                        trailing: const Icon(Icons.open_in_new),
                        onTap: () =>
                            launchUrl(Uri.parse(urlGestionAbonnementGoogle)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: Text(
                      'En langage clair : l’abonnement se renouvelle '
                      'automatiquement à la fin de chaque période '
                      '(mois ou année), sauf si vous l’annulez avant '
                      'dans les réglages du store ci-dessus. Pendant '
                      'l’essai gratuit, rien n’est prélevé si vous '
                      'annulez avant sa fin. L’annulation prend effet '
                      'à la fin de la période déjà payée : vous gardez '
                      'Premium jusque-là, et vos données restent sur '
                      'votre appareil dans tous les cas.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.espaceS),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => context.go('/cgu'),
                      child: const Text('Conditions d’utilisation'),
                    ),
                    TextButton(
                      onPressed: () => context.go('/confidentialite'),
                      child: const Text('Politique de confidentialité'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
