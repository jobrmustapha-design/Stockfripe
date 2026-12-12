import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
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
            final produits = snapshot.data;
            if (produits == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(3000),
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTokens.degradeMarque,
                    borderRadius: BorderRadius.circular(AppTokens.rayonXl),
                    boxShadow: [
                      BoxShadow(
                        color:
                            AppTokens.foretProfond.withValues(alpha: 0.28),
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
                for (final p in produits) ...[
                  Card(
                    key: Key('produit_${p.id}'),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTokens.rayonL),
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
                    await ref.read(serviceAbonnementProvider).restaurer();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Achats restaurés.'),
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
                      onPressed: () =>
                          launchUrl(Uri.parse(urlCgu)),
                      child: const Text('Conditions d’utilisation'),
                    ),
                    TextButton(
                      key: const Key('lien_confidentialite'),
                      onPressed: () =>
                          launchUrl(Uri.parse(urlConfidentialite)),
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
    await ref.read(serviceAbonnementProvider).acheter(produit.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${produit.titre} activé.')),
      );
      context.go('/reglages');
    }
  }
}
