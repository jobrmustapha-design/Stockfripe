import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../abonnement/application/gating.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../application/photo_stockage.dart';
import '../application/reposts_provider.dart';
import '../application/stock_providers.dart';
import '../domain/code_inventaire.dart';
import '../domain/dormants.dart';
import '../domain/filtres_stock.dart';
import '../../terrain/application/terrain_providers.dart';
import '../../terrain/domain/historique_prix.dart';
import '../../terrain/presentation/historique_prix_widget.dart';
import '../../partage/application/partage_providers.dart';
import '../../partage/domain/journal_article.dart';
import '../../partage/presentation/journal_article_widget.dart';
import 'photo_article_widget.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Écran « Stock » : liste des articles avec recherche, filtres
/// (statut, catégorie, plateforme, dormants) et tri.
class StockPage extends ConsumerStatefulWidget {
  const StockPage({super.key});

  @override
  ConsumerState<StockPage> createState() => _StockPageState();
}

class _StockPageState extends ConsumerState<StockPage> {
  final _controleurRecherche = TextEditingController();

  @override
  void dispose() {
    _controleurRecherche.dispose();
    super.dispose();
  }

  void _reinitialiserFiltres() {
    _controleurRecherche.clear();
    ref.read(rechercheProvider.notifier).changer('');
    ref.read(filtreStatutProvider.notifier).choisir(null);
    ref.read(filtreCategorieProvider.notifier).choisir(null);
    ref.read(filtrePlateformeProvider.notifier).choisir(null);
    ref.read(filtreDormantsProvider.notifier).choisir(false);
  }

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(articlesProvider);
    final tous = ref.watch(tousArticlesProvider).value ?? const <Article>[];
    final filtre = ref.watch(filtreStatutProvider);
    final tri = ref.watch(triProvider);
    final dormantsSeuls = ref.watch(filtreDormantsProvider);
    final categorie = ref.watch(filtreCategorieProvider);
    final plateforme = ref.watch(filtrePlateformeProvider);
    final reposts = ref.watch(repostsProvider);
    final criteres = CriteresStock(
      categorie: categorie,
      plateforme: plateforme,
      dormantsSeuls: dormantsSeuls,
      tri: tri,
      maintenant: DateTime.now(),
      reposts: reposts,
    );
    final filtresActifs =
        criteres.filtresActifs ||
        filtre != null ||
        ref.watch(rechercheProvider).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const TitreMarque('Stock'),
        actions: [
          IconButton(
            key: const Key('bouton_recherche_globale'),
            icon: const Icon(Icons.search),
            tooltip: 'Recherche globale',
            onPressed: () => context.go('/recherche'),
          ),
          IconButton(
            key: const Key('bouton_plan_baisses'),
            icon: const Icon(Icons.trending_down),
            tooltip: 'Plan de baisse des dormants',
            onPressed: () => context.go('/plan-baisses'),
          ),
          IconButton(
            key: const Key('bouton_inventaire'),
            icon: const Icon(Icons.fact_check_outlined),
            tooltip: 'Inventaire',
            onPressed: () => context.go('/inventaire'),
          ),
          PopupMenuButton<TriArticles>(
            key: const Key('menu_tri'),
            icon: const Icon(Icons.sort),
            tooltip: 'Trier',
            onSelected: (t) => ref.read(triProvider.notifier).choisir(t),
            itemBuilder: (context) => [
              for (final t in TriArticles.values)
                PopupMenuItem(
                  value: t,
                  child: Row(
                    children: [
                      if (t == tri) const Icon(Icons.check, size: 18),
                      const SizedBox(width: AppTokens.espaceS),
                      Text(t.libelle),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('bouton_nouvel_article'),
        onPressed: () => allerAjouterArticle(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Article'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: TextField(
                key: const Key('champ_recherche'),
                controller: _controleurRecherche,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un article, un code SF-0001, un lieu…',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) =>
                    ref.read(rechercheProvider.notifier).changer(v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.espaceM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppTokens.espaceS,
                    runSpacing: AppTokens.espaceS,
                    children: [
                      FilterChip(
                        key: const Key('filtre_tous'),
                        label: const Text('Tous'),
                        selected: filtre == null,
                        onSelected: (_) => ref
                            .read(filtreStatutProvider.notifier)
                            .choisir(null),
                      ),
                      for (final s in StatutArticle.values)
                        FilterChip(
                          key: Key('filtre_${s.code}'),
                          label: Text(s.libelle),
                          selected: filtre == s,
                          onSelected: (_) => ref
                              .read(filtreStatutProvider.notifier)
                              .choisir(filtre == s ? null : s),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  Wrap(
                    spacing: AppTokens.espaceS,
                    runSpacing: AppTokens.espaceS,
                    children: [
                      FilterChip(
                        key: const Key('filtre_dormants'),
                        label: const Text('Dormants (30 j et +)'),
                        selected: dormantsSeuls,
                        onSelected: (v) => ref
                            .read(filtreDormantsProvider.notifier)
                            .choisir(v),
                      ),
                      _MenuFiltre(
                        cle: const Key('filtre_categorie'),
                        libelle: categorie ?? 'Catégorie',
                        actif: categorie != null,
                        valeurs: categoriesDisponibles(tous),
                        onChoisi: (v) => ref
                            .read(filtreCategorieProvider.notifier)
                            .choisir(v),
                      ),
                      _MenuFiltre(
                        cle: const Key('filtre_plateforme'),
                        libelle: plateforme ?? 'Plateforme',
                        actif: plateforme != null,
                        valeurs: plateformesDisponibles(tous),
                        onChoisi: (v) => ref
                            .read(filtrePlateformeProvider.notifier)
                            .choisir(v),
                      ),
                      if (filtresActifs)
                        ActionChip(
                          key: const Key('filtres_reinitialiser'),
                          avatar: const Icon(Icons.restart_alt, size: 18),
                          label: const Text('Réinitialiser'),
                          onPressed: _reinitialiserFiltres,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.espaceM,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: AppTokens.hauteurBouton,
                      child: OutlinedButton.icon(
                        key: const Key('bouton_lot'),
                        onPressed: () => context.go('/stock/lot'),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Acheter un lot', maxLines: 1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  Expanded(
                    child: SizedBox(
                      height: AppTokens.hauteurBouton,
                      child: OutlinedButton.icon(
                        key: const Key('bouton_brocante'),
                        onPressed: () => context.go('/brocante'),
                        icon: const Icon(Icons.storefront_outlined),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Mode brocante', maxLines: 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Expanded(
              child: articles.when(
                loading: () => const SqueletteChargement(lignes: 5),
                error: (erreur, _) =>
                    Center(child: Text('Erreur de lecture : $erreur')),
                data: (listeBrute) {
                  final liste = filtrerTrierArticles(listeBrute, criteres);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTokens.espaceM,
                          AppTokens.espaceS,
                          AppTokens.espaceM,
                          0,
                        ),
                        child: Text(
                          liste.length <= 1
                              ? '${liste.length} article'
                              : '${liste.length} articles',
                          key: const Key('compteur_resultats'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Expanded(
                        child: liste.isEmpty
                            ? const _StockVide()
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 96),
                                itemCount: liste.length,
                                itemBuilder: (context, i) =>
                                    _CarteArticle(article: liste[i]),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockVide extends ConsumerWidget {
  const _StockVide();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EtatVideIllustre(
      icone: Icons.inventory_2_outlined,
      titre: 'Aucun article',
      message:
          'Ajoutez votre premier article avec le bouton « Article » '
          'ou depuis le Calcul rapide.',
      actionLibelle: 'Ajouter un article',
      onAction: () => allerAjouterArticle(context, ref),
    );
  }
}

class _CarteArticle extends ConsumerWidget {
  const _CarteArticle({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statut = StatutArticle.depuisCode(article.statut);
    final repost = ref.watch(repostsProvider)[article.id];

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTokens.espaceM,
        vertical: AppTokens.espaceXs,
      ),
      child: ListTile(
        key: Key('article_${article.id}'),
        leading: PhotoArticle(photoPath: article.photoPath, taille: 52),
        title: Text(article.nom),
        subtitle: Text(
          '${codeInventaire(article.id)} · ${article.categorie} · acheté ${_formatDate.format(article.dateAchat)}'
          '${article.lieuAchat.isEmpty ? '' : ' · ${article.lieuAchat}'}'
          '${_mentionDormance(article, repost)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatEuros.format(article.prixAchat),
              style: theme.textTheme.titleSmall,
            ),
            _BadgeStatut(statut: statut),
          ],
        ),
        onTap: () => _ouvrirActions(context, ref, statut),
      ),
    );
  }

  void _ouvrirActions(BuildContext context, WidgetRef ref, StatutArticle s) {
    final maintenant = DateTime.now();
    final repost = ref.read(repostsProvider)[article.id];
    final dormant = estDormant(article, maintenant, repost);
    final nouveauPrix = dormant
        ? prixApresBaisseDormant(article, maintenant, repost)
        : null;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (contextFeuille) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HistoriquePrixArticle(article: article),
              JournalArticleWidget(article: article),
              ListTile(
                key: const Key('action_annonce'),
                leading: const Icon(Icons.campaign_outlined),
                title: const Text('Créer l’annonce'),
                subtitle: Text(
                  'Titre, description et hashtags prêts à copier '
                  '(${codeInventaire(article.id)})',
                ),
                onTap: () {
                  Navigator.pop(contextFeuille);
                  context.go('/stock/${article.id}/annonce');
                },
              ),
              ListTile(
                key: const Key('action_modifier'),
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(contextFeuille);
                  context.go('/stock/${article.id}/modifier');
                },
              ),
              if (dormant && nouveauPrix != null)
                ListTile(
                  key: const Key('action_baisser_prix'),
                  leading: const Icon(Icons.trending_down_outlined),
                  title: const Text('Baisser le prix'),
                  subtitle: Text(
                    'Prix visé suggéré : ${_formatEuros.format(nouveauPrix)}',
                  ),
                  onTap: () {
                    Navigator.pop(contextFeuille);
                    _confirmerBaisse(context, ref, nouveauPrix);
                  },
                ),
              if (dormant)
                ListTile(
                  key: const Key('action_reposter'),
                  leading: const Icon(Icons.refresh_outlined),
                  title: const Text('Marquer reposté'),
                  subtitle: const Text(
                    'Relance l’annonce et repousse l’alerte dormance',
                  ),
                  onTap: () async {
                    Navigator.pop(contextFeuille);
                    await ref
                        .read(repostsProvider.notifier)
                        .marquerReposte(article.id);
                    await ref
                        .read(journalArticleProvider.notifier)
                        .enregistrer(
                          articleId: article.id,
                          type: TypeEvenementArticle.repost,
                          detail: 'Annonce repostée',
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '« ${article.nom} » marqué comme reposté.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              if (s != StatutArticle.vendu)
                ListTile(
                  key: const Key('action_marquer_vendu'),
                  leading: const Icon(Icons.sell_outlined),
                  title: const Text('Marquer vendu'),
                  onTap: () {
                    Navigator.pop(contextFeuille);
                    // Le contexte de la fiche (montée) est requis ici : celui
                    // de la feuille modale est déjà démonté.
                    _marquerVendu(context, ref);
                  },
                ),
              ListTile(
                key: const Key('action_supprimer'),
                leading: const Icon(Icons.delete_outline),
                title: const Text('Supprimer'),
                onTap: () {
                  Navigator.pop(contextFeuille);
                  _confirmerSuppression(context, ref);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmerBaisse(
    BuildContext context,
    WidgetRef ref,
    double nouveauPrix,
  ) async {
    final ancien = article.prixVenteVise;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Baisser le prix ?'),
        content: Text(
          '« ${article.nom} » : prix visé '
          '${ancien == null ? '—' : _formatEuros.format(ancien)} '
          '→ ${_formatEuros.format(nouveauPrix)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirmer_baisse'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Baisser le prix'),
          ),
        ],
      ),
    );
    if ((confirme ?? false) && context.mounted) {
      await ref
          .read(baseDeDonneesProvider)
          .modifierArticle(
            article
                .toCompanion(true)
                .copyWith(prixVenteVise: Value(nouveauPrix)),
          );
      await ref
          .read(historiquePrixProvider.notifier)
          .enregistrer(
            articleId: article.id,
            ancienPrix: ancien,
            nouveauPrix: nouveauPrix,
            source: SourceChangementPrix.baisseDormant,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Prix visé mis à jour : ${_formatEuros.format(nouveauPrix)}.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmerSuppression(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet article ?'),
        content: Text('« ${article.nom} » sera définitivement supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirmer_suppression'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(baseDeDonneesProvider).supprimerArticle(article.id);
      await supprimerPhotoArticle(article.photoPath);
    }
  }

  Future<void> _marquerVendu(BuildContext context, WidgetRef ref) async {
    final prix = TextEditingController(
      text: article.prixVenteVise == null
          ? ''
          : article.prixVenteVise!.toStringAsFixed(2).replaceAll('.', ','),
    );
    final frais = TextEditingController();
    String plateforme = article.plateforme.isEmpty
        ? 'Vinted'
        : article.plateforme;
    DateTime date = DateTime.now();

    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Vendre « ${article.nom} »'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('vente_prix_reel'),
                controller: prix,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Prix de vente réel',
                  suffixText: '€',
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              TextField(
                key: const Key('vente_frais_reels'),
                controller: frais,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Frais réels (plateforme, envoi…)',
                  suffixText: '€',
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date de vente'),
                subtitle: Text(_formatDate.format(date)),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final choisie = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    locale: const Locale('fr', 'FR'),
                  );
                  if (choisie != null) setState(() => date = choisie);
                },
              ),
              SelecteurPlateforme(
                key: const Key('vente_plateforme'),
                valeur: plateforme,
                onSelected: (v) => plateforme = v ?? plateforme,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              key: const Key('confirmer_vente'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Marquer vendu'),
            ),
          ],
        ),
      ),
    );

    if ((confirme ?? false) && context.mounted) {
      final prixReel = parseMontant(prix.text);
      if (prixReel == null) return;
      await ref
          .read(baseDeDonneesProvider)
          .marquerVendu(
            articleId: article.id,
            prixReel: prixReel,
            dateVente: date,
            fraisReels: parseMontant(frais.text) ?? 0,
            plateforme: plateforme,
          );
      await ref
          .read(journalArticleProvider.notifier)
          .enregistrer(
            articleId: article.id,
            type: TypeEvenementArticle.vente,
            detail: 'Vendu ${_formatEuros.format(prixReel)} sur $plateforme',
          );
    }
  }
}

class _BadgeStatut extends StatelessWidget {
  const _BadgeStatut({required this.statut});

  final StatutArticle statut;

  @override
  Widget build(BuildContext context) {
    final couleur = switch (statut) {
      StatutArticle.enStock => Theme.of(context).colorScheme.primary,
      StatutArticle.enVente => AppTokens.ambreAvertissement,
      StatutArticle.vendu => AppTokens.vertSucces,
    };
    return Text(
      statut.libelle,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: couleur, fontWeight: FontWeight.w600),
    );
  }
}

/// Mention « dormant » / « reposté » dans la carte article.
String _mentionDormance(Article article, DateTime? repost) {
  final maintenant = DateTime.now();
  var mention = '';
  if (repostRecent(repost, maintenant) &&
      article.statut != StatutArticle.vendu.code) {
    mention += ' · Reposté le ${_formatDate.format(repost!)}';
  }
  final palier = palierDormanceArticle(article, maintenant, repost);
  if (palier == null) return mention;
  final age = ageDormance(article, maintenant, repost);
  return '$mention · dormant $age j (palier $palier j)';
}

/// Chip-menu de filtre (catégorie / plateforme) : « Toutes » + valeurs.
class _MenuFiltre extends StatelessWidget {
  const _MenuFiltre({
    required this.cle,
    required this.libelle,
    required this.actif,
    required this.valeurs,
    required this.onChoisi,
  });

  final Key cle;
  final String libelle;
  final bool actif;
  final List<String> valeurs;
  final ValueChanged<String?> onChoisi;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      key: cle,
      tooltip: libelle,
      onSelected: onChoisi,
      itemBuilder: (context) => [
        const PopupMenuItem<String?>(value: null, child: Text('Toutes')),
        for (final v in valeurs)
          PopupMenuItem<String?>(value: v, child: Text(v)),
      ],
      child: Chip(
        avatar: Icon(actif ? Icons.check : Icons.arrow_drop_down, size: 18),
        label: Text(libelle),
        side: actif
            ? BorderSide(color: Theme.of(context).colorScheme.primary)
            : null,
      ),
    );
  }
}
