import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/code_inventaire.dart';
import '../../stock/presentation/photo_article_widget.dart';
import '../application/terrain_providers.dart';
import '../domain/inventaire.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Inventaire » (étape 21, V11) : comptage terrain des
/// articles actifs, cochés un à un (recherche + code SF), session
/// persistée reprenable, résumé des écarts à la fin. Le stock
/// lui-même n'est jamais modifié.
class InventairePage extends ConsumerStatefulWidget {
  const InventairePage({super.key});

  @override
  ConsumerState<InventairePage> createState() => _InventairePageState();
}

class _InventairePageState extends ConsumerState<InventairePage> {
  final _recherche = TextEditingController();
  FiltreInventaire _filtre = FiltreInventaire.tous;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _terminer(
    SessionInventaire session,
    List<Article> articles,
  ) async {
    final manquants = manquantsInventaire(session, articles);
    final capital = capitalManquantInventaire(session, articles);
    final progression = progressionInventaire(session, articles);
    await ref.read(sessionInventaireProvider.notifier).terminer();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('inventaire_resume'),
        title: const Text('Inventaire terminé'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${progression.trouves}/${progression.total} articles '
                'trouvés.',
              ),
              const SizedBox(height: AppTokens.espaceS),
              if (manquants.isEmpty)
                const Text('Aucun écart : tout est là, bravo !')
              else ...[
                Text(
                  '${manquants.length} manquant'
                  '${manquants.length > 1 ? 's' : ''} · capital concerné : '
                  '${_formatEuros.format(capital)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppTokens.espaceS),
                for (final a in manquants)
                  Text(
                    '• ${codeInventaire(a.id)} · ${a.nom} · '
                    '${_formatEuros.format(a.prixAchat)}',
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('inventaire_reprendre'),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(sessionInventaireProvider.notifier).reprendre();
            },
            child: const Text('Reprendre le comptage'),
          ),
          FilledButton(
            key: const Key('inventaire_resume_ok'),
            onPressed: () => Navigator.pop(context),
            child: const Text('Terminé'),
          ),
        ],
      ),
    );
  }

  Future<void> _reinitialiser() async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réinitialiser l’inventaire ?'),
        content: const Text(
          'Toutes les coches de la session en cours seront effacées. '
          'Le stock n’est pas modifié.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('inventaire_confirmer_reinitialiser'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(sessionInventaireProvider.notifier).reinitialiser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionInventaireProvider);
    final articlesAsync = ref.watch(tousArticlesProvider);
    final articles = articlesAsync.value ?? const <Article>[];
    final progression = progressionInventaire(session, articles);
    final liste = filtrerInventaire(
      session: session,
      articles: articles,
      filtre: _filtre,
      recherche: _recherche.text,
    );
    final sansAnimation = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/stock'),
        ),
        title: const TitreMarque('Inventaire'),
        actions: [
          IconButton(
            key: const Key('inventaire_reinitialiser'),
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Réinitialiser',
            onPressed: session.commencee ? _reinitialiser : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: CarteHero(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${progression.trouves}/${progression.total} '
                      'articles trouvés',
                      key: const Key('inventaire_progression'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTokens.creme,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: progression.fraction),
                      duration: sansAnimation
                          ? Duration.zero
                          : AppTokens.dureeNormale,
                      curve: Curves.easeOutCubic,
                      builder: (context, valeur, _) => LinearProgressIndicator(
                        value: valeur,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(99),
                        color: AppTokens.cyanElectrique,
                        backgroundColor: AppTokens.creme.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    Text(
                      session.terminee
                          ? 'Session terminée — reprenez-la ou '
                                'réinitialisez pour recompter.'
                          : 'Cochez chaque article présent. La session '
                                'est conservée : reprenez plus tard.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTokens.creme.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.espaceM,
              ),
              child: TextField(
                key: const Key('inventaire_recherche'),
                controller: _recherche,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un nom, un code SF-0001…',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.espaceM,
              ),
              child: Wrap(
                spacing: AppTokens.espaceS,
                children: [
                  for (final f in FiltreInventaire.values)
                    FilterChip(
                      key: Key('inventaire_filtre_${f.name}'),
                      label: Text(f.libelle),
                      selected: _filtre == f,
                      onSelected: (_) => setState(() => _filtre = f),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Expanded(
              child: articlesAsync.isLoading
                  ? const SqueletteChargement(lignes: 5)
                  : progression.total == 0
                  ? const EtatVideIllustre(
                      icone: Icons.fact_check_outlined,
                      titre: 'Aucun article actif',
                      message:
                          'Ajoutez des articles au stock pour lancer '
                          'un inventaire.',
                    )
                  : liste.isEmpty
                  ? const EtatVideIllustre(
                      icone: Icons.search_off_outlined,
                      titre: 'Rien dans cette vue',
                      message:
                          'Changez de filtre ou de recherche pour '
                          'continuer le comptage.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: AppTokens.espaceM),
                      itemCount: liste.length,
                      itemBuilder: (context, i) {
                        final a = liste[i];
                        final trouve = session.trouves.contains(a.id);
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppTokens.espaceM,
                            vertical: AppTokens.espaceXs,
                          ),
                          child: CheckboxListTile(
                            key: Key('inventaire_article_${a.id}'),
                            value: trouve,
                            onChanged: (_) => ref
                                .read(sessionInventaireProvider.notifier)
                                .basculer(a.id),
                            secondary: PhotoArticle(
                              photoPath: a.photoPath,
                              taille: 44,
                            ),
                            title: Text(
                              a.nom,
                              style: TextStyle(
                                decoration: trouve
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              '${codeInventaire(a.id)} · ${a.categorie}'
                              '${a.lieuAchat.isEmpty ? '' : ' · ${a.lieuAchat}'}'
                              ' · ${_formatEuros.format(a.prixAchat)}',
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: SizedBox(
                width: double.infinity,
                height: AppTokens.hauteurBouton,
                child: FilledButton.icon(
                  key: const Key('inventaire_terminer'),
                  onPressed: progression.total == 0
                      ? null
                      : () => _terminer(session, articles),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Terminer et voir les écarts'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
