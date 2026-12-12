import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../plateformes/application/plateformes_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../application/terrain_providers.dart';
import '../domain/recherche_globale.dart';

/// Écran « Recherche » (étape 21, V11) : une requête cherche partout
/// (articles, ventes, dépenses, plateformes, aide), résultats groupés
/// par type, requêtes récentes locales effaçables.
class RechercheGlobalePage extends ConsumerStatefulWidget {
  const RechercheGlobalePage({super.key});

  @override
  ConsumerState<RechercheGlobalePage> createState() =>
      _RechercheGlobalePageState();
}

class _RechercheGlobalePageState extends ConsumerState<RechercheGlobalePage> {
  final _champ = TextEditingController();

  @override
  void dispose() {
    _champ.dispose();
    super.dispose();
  }

  IconData _icone(TypeResultatRecherche type) => switch (type) {
    TypeResultatRecherche.article => Icons.inventory_2_outlined,
    TypeResultatRecherche.vente => Icons.sell_outlined,
    TypeResultatRecherche.depense => Icons.receipt_long_outlined,
    TypeResultatRecherche.plateforme => Icons.storefront_outlined,
    TypeResultatRecherche.aide => Icons.help_outline,
  };

  Future<void> _ouvrir(ResultatRecherche resultat) async {
    await ref.read(recherchesRecentesProvider.notifier).memoriser(_champ.text);
    if (mounted) context.go(resultat.route);
  }

  @override
  Widget build(BuildContext context) {
    final requete = _champ.text;
    final recentes = ref.watch(recherchesRecentesProvider);
    final resultats = chercherPartout(
      requete: requete,
      articles: ref.watch(tousArticlesProvider).value ?? const [],
      ventes: ref.watch(ventesProvider).value ?? const [],
      depenses: ref.watch(depensesProvider).value ?? const [],
      plateformes: [for (final p in ref.watch(plateformesProvider)) p.nom],
    );
    final groupes = grouperResultats(resultats);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const TitreMarque('Recherche'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: TextField(
                key: const Key('recherche_globale_champ'),
                controller: _champ,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Article, code SF, vente, dépense, aide…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: requete.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Effacer',
                          onPressed: () => setState(_champ.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (v) =>
                    ref.read(recherchesRecentesProvider.notifier).memoriser(v),
              ),
            ),
            Expanded(
              child: requete.trim().isEmpty
                  ? _Recentes(
                      recentes: recentes,
                      onChoisir: (r) => setState(() => _champ.text = r),
                      onEffacer: () => ref
                          .read(recherchesRecentesProvider.notifier)
                          .effacer(),
                    )
                  : groupes.isEmpty
                  ? const EtatVideIllustre(
                      icone: Icons.search_off_outlined,
                      titre: 'Aucun résultat',
                      message:
                          'Essayez un nom d’article, un code SF-0001, '
                          'une plateforme ou un mot de l’aide.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: AppTokens.espaceM),
                      children: [
                        for (final groupe in groupes) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppTokens.espaceM,
                              AppTokens.espaceM,
                              AppTokens.espaceM,
                              AppTokens.espaceS,
                            ),
                            child: TitreSection(titre: groupe.type.libelle),
                          ),
                          for (final r in groupe.resultats)
                            Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppTokens.espaceM,
                                vertical: AppTokens.espaceXs,
                              ),
                              child: ListTile(
                                key: Key(
                                  'recherche_resultat_${r.type.name}_'
                                  '${r.route}',
                                ),
                                leading: Icon(_icone(r.type)),
                                title: Text(r.titre),
                                subtitle: Text(r.sousTitre),
                                trailing: const Icon(
                                  Icons.chevron_right_outlined,
                                ),
                                onTap: () => _ouvrir(r),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Recentes extends StatelessWidget {
  const _Recentes({
    required this.recentes,
    required this.onChoisir,
    required this.onEffacer,
  });

  final List<String> recentes;
  final ValueChanged<String> onChoisir;
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context) {
    if (recentes.isEmpty) {
      return const EtatVideIllustre(
        icone: Icons.travel_explore_outlined,
        titre: 'Cherchez partout',
        message:
            'Articles, ventes, dépenses, plateformes et aide : '
            'une seule recherche, sans accents à se soucier.',
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.espaceM),
      children: [
        Row(
          children: [
            const Expanded(child: TitreSection(titre: 'Recherches récentes')),
            TextButton.icon(
              key: const Key('recherche_effacer_recentes'),
              onPressed: onEffacer,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Effacer'),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.espaceS),
        Wrap(
          spacing: AppTokens.espaceS,
          runSpacing: AppTokens.espaceS,
          children: [
            for (final r in recentes)
              ActionChip(
                key: Key('recherche_recente_$r'),
                avatar: const Icon(Icons.history, size: 18),
                label: Text(r),
                onPressed: () => onChoisir(r),
              ),
          ],
        ),
      ],
    );
  }
}
