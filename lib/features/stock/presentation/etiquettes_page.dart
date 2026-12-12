import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../application/stock_providers.dart';
import '../domain/code_inventaire.dart';
import 'photo_article_widget.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Étiquettes » (étape 15, V6) : codes inventaire des
/// articles actifs, à copier/partager en texte prêt à imprimer
/// (coller sur les boîtes/sachets pour retrouver un article par son
/// code dans la recherche du Stock).
class EtiquettesPage extends ConsumerWidget {
  const EtiquettesPage({super.key});

  Future<void> _copier(BuildContext context, String texte) async {
    await Clipboard.setData(ClipboardData(text: texte));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Étiquettes copiées.')));
    }
  }

  Future<void> _partager(BuildContext context, String texte) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: texte, subject: 'Étiquettes StockFripe'),
      );
    } catch (_) {
      if (context.mounted) await _copier(context, texte);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final articles = ref.watch(tousArticlesProvider).value ?? const <Article>[];
    final actifs = [
      for (final a in articles)
        if (a.statut != StatutArticle.vendu.code) a,
    ]..sort((a, b) => a.id.compareTo(b.id));
    final texte = texteEtiquettes(articles);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const Text('Étiquettes inventaire'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Text(
              'Un code par article (SF-0001, SF-0002…) avec son QR '
              'code. Collez l’étiquette sur vos boîtes ou sachets : '
              'le QR contient le code, le nom et le prix, et le code '
              'se tape aussi dans la recherche du Stock.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTokens.espaceM),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                OutlinedButton.icon(
                  key: const Key('etiquettes_copier'),
                  onPressed: () => _copier(context, texte),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copier les étiquettes'),
                ),
                FilledButton.icon(
                  key: const Key('etiquettes_partager'),
                  onPressed: () => _partager(context, texte),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Partager / imprimer'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceL),
            if (actifs.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.espaceL),
                  child: Text(
                    'Aucun article actif : ajoutez un article au stock '
                    'pour obtenir sa première étiquette.',
                  ),
                ),
              )
            else
              for (final article in actifs)
                Card(
                  key: Key('etiquette_${article.id}'),
                  margin: const EdgeInsets.only(bottom: AppTokens.espaceS),
                  child: InkWell(
                    onTap: () => context.go('/stock/${article.id}/annonce'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.espaceM),
                      child: Row(
                        children: [
                          PhotoArticle(
                            photoPath: article.photoPath,
                            taille: 48,
                          ),
                          const SizedBox(width: AppTokens.espaceM),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${codeInventaire(article.id)} · '
                                  '${article.nom}',
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '${article.categorie} · '
                                  '${StatutArticle.depuisCode(article.statut).libelle}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppTokens.espaceXs),
                                Text(
                                  _formatEuros.format(prixEtiquette(article)),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTokens.espaceM),
                          // Fond blanc + marge : lisible par les
                          // scanners en clair comme en sombre.
                          Container(
                            key: Key('etiquette_qr_${article.id}'),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppTokens.rayonS,
                              ),
                            ),
                            child: QrImageView(
                              data: texteQrEtiquette(article),
                              size: 72,
                              backgroundColor: Colors.white,
                              semanticsLabel:
                                  'QR code ${codeInventaire(article.id)}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
