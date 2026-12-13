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
    final message = messagePubliciteDuJour(DateTime.now());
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
        // Toute la bannière est cliquable (cible large, pas de bouton
        // « Découvrir » qui volait la moitié de la largeur et tronquait le
        // message). La croix reste un bouton à part.
        child: Material(
          key: const Key('banniere_publicite'),
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: _degradeBanniere,
              borderRadius: BorderRadius.circular(AppTokens.rayonL),
              border: Border.all(
                color: AppTokens.cyanElectrique.withValues(alpha: 0.35),
              ),
            ),
            child: InkWell(
              key: const Key('publicite_decouvrir'),
              borderRadius: BorderRadius.circular(AppTokens.rayonL),
              onTap: () => context.go('/abonnement'),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppTokens.espaceM,
                  top: AppTokens.espaceXs,
                  bottom: AppTokens.espaceXs,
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
                            'Publicité',
                            maxLines: 1,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTokens.limeAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            message,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTokens.creme,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTokens.creme),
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
        ),
      ),
    );
  }
}

/// Dégradé plus sombre que le dégradé signature : le texte crème et cyan
/// reste lisible (contraste ≥ 5) sur toute la largeur de la bannière.
const _degradeBanniere = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [AppTokens.nuitProfonde, AppTokens.foretProfond, Color(0xFF173F9E)],
);
