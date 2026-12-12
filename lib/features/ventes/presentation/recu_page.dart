import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../compte/application/compte_providers.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../contacts/domain/contacts.dart';
import '../../contacts/presentation/choix_contact.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../stock/application/stock_providers.dart';
import '../domain/recu_vente.dart';

/// Écran « Reçu de vente » (étape 17, V8) : trace élégante et
/// honnête d'une vente entre particuliers, à copier ou partager.
/// Ce n'est pas une facture (mention TVA non applicable affichée).
class RecuPage extends ConsumerWidget {
  const RecuPage({super.key, required this.venteId});

  final int venteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesProvider);
    final boutique = ref.watch(nomBoutiqueProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/ventes'),
        ),
        title: const TitreMarque('Reçu de vente'),
      ),
      body: SafeArea(
        child: ventes.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (liste) {
            final correspondances = liste
                .where((v) => v.vente.id == venteId)
                .toList();
            if (correspondances.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.espaceL),
                  child: Text(
                    'Cette vente est introuvable (peut-être supprimée).',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final vente = correspondances.first;
            final recu = construireRecu(vente, boutique: boutique);
            final acheteurId = contactDeArticle(
              ref.watch(liaisonsAcheteurProvider),
              vente.article.id,
              ref.watch(contactsProvider),
              type: TypeContact.acheteur,
            )?.id;
            return ListView(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                Card(
                  key: const Key('recu_carte'),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: AppTokens.degradeMarque,
                        ),
                        padding: const EdgeInsets.all(AppTokens.espaceL),
                        child: Row(
                          children: [
                            const LogoMarque(taille: 52),
                            const SizedBox(width: AppTokens.espaceM),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recu.boutique,
                                    key: const Key('recu_boutique'),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: AppTokens.creme),
                                  ),
                                  Text(
                                    'Reçu de vente',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppTokens.creme.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              recu.numero,
                              key: const Key('recu_numero'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppTokens.limeAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppTokens.espaceL),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recu.articleNom,
                              key: const Key('recu_article'),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppTokens.espaceXs),
                            Text(
                              '${recu.codeArticle} · ${recu.categorie}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppTokens.espaceM),
                            Row(
                              children: [
                                BadgePlateformeParNom(
                                  nom: recu.plateforme,
                                  taille: 36,
                                ),
                                const SizedBox(width: AppTokens.espaceS),
                                Expanded(child: Text(recu.plateforme)),
                                Text(formaterDateRecu(recu.dateVente)),
                              ],
                            ),
                            const Divider(height: AppTokens.espaceXl),
                            _LigneRecu(
                              libelle: 'Prix de vente',
                              valeur: formaterEurosRecu(recu.prix),
                              cle: const Key('recu_prix'),
                              gras: true,
                            ),
                            if (recu.frais > 0) ...[
                              const SizedBox(height: AppTokens.espaceS),
                              _LigneRecu(
                                libelle: 'Frais',
                                valeur: formaterEurosRecu(recu.frais),
                                cle: const Key('recu_frais'),
                              ),
                            ],
                            const SizedBox(height: AppTokens.espaceL),
                            Container(
                              padding: const EdgeInsets.all(AppTokens.espaceM),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(
                                  AppTokens.rayonM,
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 18),
                                  SizedBox(width: AppTokens.espaceS),
                                  Expanded(child: Text(mentionRecu)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.espaceM),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppTokens.hauteurBouton,
                        child: OutlinedButton.icon(
                          key: const Key('recu_copier'),
                          onPressed: () => _copier(context, recu),
                          icon: const Icon(Icons.copy_outlined),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Copier', maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTokens.espaceS),
                    Expanded(
                      child: SizedBox(
                        height: AppTokens.hauteurBouton,
                        child: FilledButton.icon(
                          key: const Key('recu_partager'),
                          onPressed: () => _partager(context, recu),
                          icon: const Icon(Icons.share_outlined),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Partager', maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.espaceM),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ChoixContact(
                          key: const Key('recu_acheteur'),
                          type: TypeContact.acheteur,
                          valeur: acheteurId,
                          onSelected: (v) => ref
                              .read(liaisonsAcheteurProvider.notifier)
                              .lier(vente.article.id, v),
                        ),
                        const SizedBox(height: AppTokens.espaceS),
                        Text(
                          'Liaison interne pour vos statistiques par '
                          'contact : elle n’apparaît pas sur le reçu '
                          'copié ou partagé.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _copier(BuildContext context, RecuVente recu) async {
    await Clipboard.setData(ClipboardData(text: recu.texte));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reçu copié.')));
    }
  }

  Future<void> _partager(BuildContext context, RecuVente recu) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: recu.texte, subject: 'Reçu de vente ${recu.numero}'),
      );
    } catch (_) {
      if (context.mounted) await _copier(context, recu);
    }
  }
}

class _LigneRecu extends StatelessWidget {
  const _LigneRecu({
    required this.libelle,
    required this.valeur,
    required this.cle,
    this.gras = false,
  });

  final String libelle;
  final String valeur;
  final Key cle;
  final bool gras;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = gras
        ? theme.textTheme.titleSmall
        : theme.textTheme.bodyMedium;
    return Row(
      children: [
        Expanded(child: Text(libelle, style: style)),
        Text(valeur, key: cle, style: style),
      ],
    );
  }
}
