import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../application/accomplissements_providers.dart';
import '../domain/nouveautes.dart';

/// Écran « Nouveautés » (étape 28, V18) : résumé des versions 2.0
/// à 3.0. L'ouverture marque la version actuelle comme vue, ce qui
/// fait disparaître le badge discret dans Réglages / Mon compte.
class NouveautesPage extends ConsumerStatefulWidget {
  const NouveautesPage({super.key});

  @override
  ConsumerState<NouveautesPage> createState() => _NouveautesPageState();
}

class _NouveautesPageState extends ConsumerState<NouveautesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(badgeNouveautesProvider.notifier).marquerVues();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Nouveautés'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            CarteHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'StockFripe $versionActuelle',
                    key: const Key('nouveautes_version_actuelle'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppTokens.limeAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceXs),
                  Text(
                    'Le cap des 3.0 : trophées, soldes complètes '
                    'et récap hebdomadaire. Merci de faire grandir '
                    'votre boutique avec StockFripe !',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            for (final nouveaute in nouveautesVersions) ...[
              Card(
                key: Key('nouveautes_${nouveaute.version}'),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(
                            label: Text('v${nouveaute.version}'),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: AppTokens.espaceS),
                          Expanded(
                            child: Text(
                              nouveaute.titre,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      for (final point in nouveaute.points)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTokens.espaceXs,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(child: Text(point)),
                            ],
                          ),
                        ),
                    ],
                  ),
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
