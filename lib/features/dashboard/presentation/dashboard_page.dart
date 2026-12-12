import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../application/stats_providers.dart';
import 'graphique_benefices.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Tableau de bord » : indicateurs clés et graphique des
/// bénéfices des 6 derniers mois.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statistiquesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: SafeArea(
        child: stats.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (s) => ListView(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            children: [
              if (s.nombreVendus == 0)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: Text(
                      'Aucune vente pour le moment : les indicateurs '
                      's’afficheront dès la première vente.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_benefice_mois'),
                      titre: 'Bénéfice du mois',
                      valeur: _formatEuros.format(s.beneficeMois),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_benefice_annee'),
                      titre: 'Bénéfice de l’année',
                      valeur: _formatEuros.format(s.beneficeAnnee),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_ca'),
                      titre: 'CA de l’année',
                      valeur: _formatEuros.format(s.chiffreAffairesAnnee),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_vendus'),
                      titre: 'Articles vendus',
                      valeur: '${s.nombreVendus}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_delai'),
                      titre: 'Délai moyen de vente',
                      valeur: s.delaiMoyenJours == null
                          ? '—'
                          : '${s.delaiMoyenJours!.round()} j',
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_valeur_stock'),
                      titre: 'Valeur du stock',
                      valeur: _formatEuros.format(s.valeurStock),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Bénéfices des 6 derniers mois',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: GraphiqueBenefices(
                    key: const Key('graphique_benefices'),
                    donnees: s.beneficesParMois,
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Meilleures catégories',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              if (s.beneficesParCategorie.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.espaceM),
                    child: Text('Aucune catégorie vendue pour le moment.'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final c in s.beneficesParCategorie.take(3))
                        ListTile(
                          key: Key('categorie_${c.key}'),
                          title: Text(c.key),
                          trailing: Text(
                            '${c.value >= 0 ? '+' : ''}${_formatEuros.format(c.value)}',
                            style: TextStyle(
                              color: c.value >= 0
                                  ? AppTokens.vertSucces
                                  : AppTokens.rougeErreur,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteIndicateur extends StatelessWidget {
  const _CarteIndicateur({
    required this.cle,
    required this.titre,
    required this.valeur,
  });

  final Key cle;
  final String titre;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppTokens.espaceXs),
            Text(valeur, key: cle, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
