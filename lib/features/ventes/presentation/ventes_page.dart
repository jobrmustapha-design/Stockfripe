import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../stock/application/stock_providers.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Écran « Ventes » : articles vendus avec leur marge réelle.
class VentesPage extends ConsumerWidget {
  const VentesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ventes = ref.watch(ventesProvider);

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Ventes')),
      body: SafeArea(
        child: ventes.when(
          loading: () => const SqueletteChargement(lignes: 5),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (liste) => liste.isEmpty
              ? EtatVideIllustre(
                  icone: Icons.sell_outlined,
                  titre: 'Aucune vente',
                  message:
                      'Marquez un article « vendu » depuis le Stock : '
                      'sa marge réelle apparaîtra ici.',
                  actionLibelle: 'Voir mon stock',
                  onAction: () => context.go('/stock'),
                )
              : ListView.builder(
                  itemCount: liste.length,
                  itemBuilder: (context, i) {
                    final v = liste[i];
                    final positive = v.margeReelle >= 0;
                    return ApparitionDouce(
                      index: i,
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppTokens.espaceM,
                          vertical: AppTokens.espaceXs,
                        ),
                        child: ListTile(
                          key: Key('vente_${v.vente.id}'),
                          onTap: () => context.go('/ventes/recu/${v.vente.id}'),
                          title: Text(v.article.nom),
                          subtitle: Text(
                            'Vendu le ${_formatDate.format(v.vente.dateVente)}'
                            ' · ${v.vente.plateforme}'
                            ' · ${v.delaiVenteJours} j de détention',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _formatEuros.format(v.vente.prixReel),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                  Text(
                                    '${positive ? '+' : ''}${_formatEuros.format(v.margeReelle)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: positive
                                              ? AppTokens.vertSucces
                                              : AppTokens.rougeErreur,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: AppTokens.espaceS),
                              const Icon(Icons.receipt_long_outlined),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
