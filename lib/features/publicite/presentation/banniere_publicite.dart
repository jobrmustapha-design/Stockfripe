import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../domain/publicite.dart';

/// Fermeture de la bannière pour la session en cours (non persistée :
/// elle réapparaît au prochain lancement, Premium la supprime).
class PubliciteFermeeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void fermer() => state = true;
}

final publiciteFermeeProvider = NotifierProvider<PubliciteFermeeNotifier, bool>(
  PubliciteFermeeNotifier.new,
);

/// Bannière publicitaire maison : visible uniquement en version
/// gratuite, dans les onglets principaux. Point d'intégration futur
/// AdMob : remplacer le contenu de cette carte par l'AdWidget, en
/// gardant la même logique d'affichage (domain/publicite.dart).
class BannierePublicite extends ConsumerWidget {
  const BannierePublicite({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(premiumProvider).value ?? false;
    final fermee = ref.watch(publiciteFermeeProvider);
    final afficher = doitAfficherPublicite(
      premium: premium,
      fermeePourSession: fermee,
      ecran: EcranPublicite.onglets,
    );
    if (!afficher) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppTokens.dureeNormale,
      curve: Curves.easeOutCubic,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.espaceM,
          AppTokens.espaceS,
          AppTokens.espaceM,
          0,
        ),
        child: Container(
          key: const Key('banniere_publicite'),
          decoration: BoxDecoration(
            gradient: AppTokens.degradeSignature,
            borderRadius: BorderRadius.circular(AppTokens.rayonL),
            border: Border.all(
              color: AppTokens.cyanElectrique.withValues(alpha: 0.35),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.espaceM,
              vertical: AppTokens.espaceS,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.workspace_premium_outlined,
                  color: AppTokens.dorePremium,
                ),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Publicité · StockFripe Premium',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTokens.limeAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        messagePubliciteDuJour(DateTime.now()),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTokens.creme,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('publicite_decouvrir'),
                  onPressed: () => context.go('/abonnement'),
                  child: const Text(
                    'Découvrir',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: AppTokens.limeAccent,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('publicite_fermer'),
                  tooltip: 'Masquer pour cette session',
                  onPressed: () =>
                      ref.read(publiciteFermeeProvider.notifier).fermer(),
                  icon: const Icon(Icons.close, color: AppTokens.creme),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
