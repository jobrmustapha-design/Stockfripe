import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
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
      appBar: AppBar(title: const Text('Premium')),
      body: SafeArea(
        child: FutureBuilder<List<ProduitAbonnement>>(
          future: ref.read(serviceAbonnementProvider).produits(),
          builder: (context, snapshot) {
            final produits = snapshot.data;
            if (produits == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 64,
                  color: theme.colorScheme.primary,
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
                  'ce plafond.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppTokens.espaceL),
                for (final p in produits) ...[
                  Card(
                    key: Key('produit_${p.id}'),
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
