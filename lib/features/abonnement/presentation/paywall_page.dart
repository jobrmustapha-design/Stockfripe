import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../application/abonnement_providers.dart';
import '../domain/abonnement.dart';

/// Écran d'abonnement (paywall) : prix lus depuis le fournisseur,
/// essai gratuit, renouvellement automatique, restauration et liens légaux.
class PaywallPage extends ConsumerWidget {
  const PaywallPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Premium')),
      body: SafeArea(
        child: FutureBuilder<List<ProduitAbonnement>>(
          future: ref.read(serviceAbonnementProvider).produits(),
          builder: (context, snapshot) {
            if (snapshot.data == null && !snapshot.hasError) {
              return const SqueletteChargement(lignes: 4, hauteurLigne: 88);
            }
            // Erreur réseau ou catalogue vide : message clair plus bas.
            final produits = snapshot.data ?? const <ProduitAbonnement>[];
            return ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(3000),
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTokens.degradePremium,
                    borderRadius: BorderRadius.circular(AppTokens.rayonXl),
                    boxShadow: [
                      BoxShadow(
                        color: AppTokens.foretProfond.withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.espaceL,
                    vertical: AppTokens.espaceM,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LogoMarque(taille: 48),
                      SizedBox(width: AppTokens.espaceM),
                      Icon(
                        Icons.workspace_premium_outlined,
                        size: 40,
                        color: AppTokens.dorePremium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Text(
                  'Passez à Premium',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppTokens.espaceS),
                Text(
                  'La version gratuite gère jusqu’à '
                  '$plafondArticlesGratuits articles actifs. Premium lève '
                  'ce plafond et supprime la publicité.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppTokens.espaceM),
                if (produits.isEmpty) ...[
                  Card(
                    key: const Key('abonnements_indisponibles'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.espaceM),
                      child: Text(
                        'Les abonnements ne sont pas disponibles pour le '
                        'moment. Vérifiez votre connexion puis réessayez '
                        'dans quelques instants.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                ],
                for (final p in produits) ...[
                  Card(
                    key: Key('produit_${p.id}'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTokens.rayonL),
                      side: const BorderSide(
                        color: AppTokens.dorePremium,
                        width: 1.4,
                      ),
                    ),
                    child: ListTile(
                      title: Text(p.titre),
                      subtitle: Text(
                        '${p.prixFormate} / ${p.periode}'
                        '${p.essaiJours > 0 ? ' · essai gratuit de ${p.essaiJours} jours' : ''}'
                        '\nRenouvellement automatique, résiliable à tout moment.',
                      ),
                      isThreeLine: true,
                      trailing: FilledButton(
                        key: Key('acheter_${p.id}'),
                        onPressed: () => _acheter(context, ref, p),
                        child: const Text('Choisir'),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                ],
                const Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppTokens.espaceS,
                  runSpacing: AppTokens.espaceS,
                  children: [
                    Chip(
                      avatar: Icon(Icons.all_inclusive, size: 18),
                      label: Text('Articles illimités'),
                    ),
                    Chip(
                      avatar: Icon(Icons.block_outlined, size: 18),
                      label: Text('Sans publicité'),
                    ),
                    Chip(
                      avatar: Icon(Icons.lock_outline, size: 18),
                      label: Text('Données 100 % locales'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.espaceM),
                TextButton(
                  key: const Key('restaurer_achats'),
                  onPressed: () async {
                    final service = ref.read(serviceAbonnementProvider);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await service.restaurer();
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
                  child: const Text('Restaurer mes achats'),
                ),
                const SizedBox(height: AppTokens.espaceS),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      key: const Key('lien_cgu'),
                      onPressed: () => context.go('/cgu'),
                      child: const Text('Conditions d’utilisation'),
                    ),
                    TextButton(
                      key: const Key('lien_confidentialite'),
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

  Future<void> _acheter(
    BuildContext context,
    WidgetRef ref,
    ProduitAbonnement produit,
  ) async {
    final service = ref.read(serviceAbonnementProvider);
    final messenger = ScaffoldMessenger.of(context);
    final routeur = GoRouter.of(context);
    try {
      await service.acheter(produit.id);
      // Une fenêtre d'achat fermée n'est pas une erreur : on ne confirme
      // « activé » que si Premium est réellement actif.
      final premium = await service.estPremium();
      if (!premium) return;
      messenger.showSnackBar(
        SnackBar(content: Text('${produit.titre} activé.')),
      );
      routeur.go('/reglages');
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'L’achat n’a pas abouti. Vérifiez votre connexion et '
            'réessayez ; si vous avez été débité, utilisez « Restaurer '
            'mes achats ».',
          ),
        ),
      );
    }
  }
}
