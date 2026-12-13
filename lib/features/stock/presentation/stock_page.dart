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
import '../../compte/application/articles_boutique_provider.dart';
import '../../compte/application/boutiques_provider.dart';
import '../../compte/domain/articles_boutique.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../contacts/domain/contacts.dart';
import '../../contacts/presentation/choix_contact.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../application/photo_stockage.dart';
import '../application/rappels_repost_provider.dart';
import '../application/reposts_provider.dart';
import '../application/stock_providers.dart';
import '../domain/code_inventaire.dart';
import '../domain/dormants.dart';
import '../domain/filtres_stock.dart';
import '../domain/rappels_repost.dart';
import '../domain/selection_stock.dart';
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

  /// Sélection multiple (V16) : cocher des articles pour les
  /// rattacher à une boutique ou les reposter en lot.
  bool _modeSelection = false;
  Set<int> _selection = const {};

  void _basculerModeSelection() {
    setState(() {
      _modeSelection = !_modeSelection;
      if (!_modeSelection) _selection = const {};
    });
  }

  void _terminerSelection() {
    setState(() {
      _modeSelection = false;
      _selection = const {};
    });
  }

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
    ref.read(filtreBoutiqueProvider.notifier).choisir(null);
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
    final filtreBoutique = ref.watch(filtreBoutiqueProvider);
    final mappingBoutique = ref.watch(articlesBoutiqueProvider);
    final boutiques = ref.watch(boutiquesProvider);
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
        filtreBoutique != null ||
        ref.watch(rechercheProvider).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: _modeSelection
            ? Text('${_selection.length} sélectionné(s)')
            : const TitreMarque('Stock'),
        actions: [
          IconButton(
            key: const Key('bouton_selection'),
            icon: Icon(_modeSelection ? Icons.close : Icons.checklist_outlined),
            tooltip: _modeSelection
                ? 'Quitter la sélection'
                : 'Sélection multiple',
            onPressed: _basculerModeSelection,
          ),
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
            // Deux rangées défilantes horizontalement : les filtres ne
            // mangent plus la moitié de l'écran avant le premier article.
            Padding(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RangeeDefilante(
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
                  _RangeeDefilante(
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
                      PopupMenuButton<String?>(
                        key: const Key('filtre_boutique'),
                        tooltip: 'Boutique',
                        onSelected: (v) => ref
                            .read(filtreBoutiqueProvider.notifier)
                            .choisir(v),
                        itemBuilder: (context) => [
                          const PopupMenuItem<String?>(
                            value: null,
                            child: Text('Toutes les boutiques'),
                          ),
                          const PopupMenuItem<String?>(
                            value: filtreSansBoutique,
                            child: Text('Sans boutique'),
                          ),
                          for (final boutique in boutiques.boutiques)
                            PopupMenuItem<String?>(
                              value: boutique.id,
                              child: Text(boutique.nomAffiche),
                            ),
                        ],
                        child: Chip(
                          avatar: Icon(
                            filtreBoutique != null
                                ? Icons.check
                                : Icons.arrow_drop_down,
                            size: 18,
                          ),
                          label: Text(
                            filtreBoutique == null
                                ? 'Boutique'
                                : filtreBoutique == filtreSansBoutique
                                ? 'Sans boutique'
                                : boutiques.boutiques
                                          .where((b) => b.id == filtreBoutique)
                                          .firstOrNull
                                          ?.nomAffiche ??
                                      'Boutique',
                          ),
                          side: filtreBoutique != null
                              ? BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                        ),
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
                  final liste = filtrerArticlesParBoutique(
                    filtrerTrierArticles(listeBrute, criteres),
                    mappingBoutique,
                    boutiques,
                    filtreBoutique,
                  );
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
                                itemBuilder: (context, i) => _CarteArticle(
                                  article: liste[i],
                                  modeSelection: _modeSelection,
                                  selectionne: _selection.contains(liste[i].id),
                                  onBasculerSelection: () => setState(
                                    () => _selection = basculerSelection(
                                      _selection,
                                      liste[i].id,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      if (_modeSelection)
                        _BarreSelection(
                          selection: selectionVisible(_selection, liste),
                          articlesVisibles: liste,
                          onTermine: _terminerSelection,
                          onToutCocher: () => setState(
                            () => _selection = toutCocherOuDecocher(
                              _selection,
                              liste,
                            ),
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
  const _CarteArticle({
    required this.article,
    this.modeSelection = false,
    this.selectionne = false,
    this.onBasculerSelection,
  });

  final Article article;

  /// Sélection multiple (V16) : le tap coche au lieu d'ouvrir les
  /// actions, une case remplace la photo.
  final bool modeSelection;
  final bool selectionne;
  final VoidCallback? onBasculerSelection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statut = StatutArticle.depuisCode(article.statut);
    final repost = ref.watch(repostsProvider)[article.id];
    final boutiques = ref.watch(boutiquesProvider);
    final boutiqueId = boutiqueDeArticle(
      ref.watch(articlesBoutiqueProvider),
      article.id,
      boutiques,
    );
    final nomBoutique = boutiqueId == null
        ? null
        : boutiques.boutiques
              .where((b) => b.id == boutiqueId)
              .firstOrNull
              ?.nomAffiche;
    // Campagne soldes active (V17) : badge -X % et prix barré,
    // retirés automatiquement après la date de fin.
    final campagne =
        statut == StatutArticle.vendu || article.prixVenteVise == null
        ? null
        : campagnePourArticle(
            ref.watch(campagnesSoldesProvider),
            article.id,
            DateTime.now(),
          );
    final promo = campagne == null
        ? null
        : prixPromo(article.prixVenteVise!, campagne.pourcentage);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTokens.espaceM,
        vertical: AppTokens.espaceXs,
      ),
      child: ListTile(
        key: Key('article_${article.id}'),
        selected: modeSelection && selectionne,
        leading: modeSelection
            ? Checkbox(
                key: Key('selection_${article.id}'),
                value: selectionne,
                onChanged: (_) => onBasculerSelection?.call(),
              )
            : PhotoArticle(photoPath: article.photoPath, taille: 52),
        title: Text(article.nom),
        subtitle: Text(
          '${codeInventaire(article.id)} · ${article.categorie} · acheté ${_formatDate.format(article.dateAchat)}'
          '${article.lieuAchat.isEmpty ? '' : ' · ${article.lieuAchat}'}'
          '${nomBoutique == null ? '' : ' · $nomBoutique'}'
          '${campagne == null ? '' : ' · Soldes -${campagne.pourcentage} % '
                    'jusqu’au ${_formatDate.format(campagne.dateFin)}'}'
          '${_mentionDormance(article, repost)}',
        ),
        trailing: campagne == null || promo == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatEuros.format(article.prixAchat),
                    style: theme.textTheme.titleSmall,
                  ),
                  _BadgeStatut(statut: statut),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    key: Key('promo_badge_${article.id}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.espaceS,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppTokens.rayonS),
                    ),
                    child: Text(
                      '-${campagne.pourcentage} %',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    _formatEuros.format(promo),
                    key: Key('promo_prix_${article.id}'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    _formatEuros.format(article.prixVenteVise),
                    key: Key('promo_prix_barre_${article.id}'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
        onTap: modeSelection
            ? onBasculerSelection
            : () => _ouvrirActions(context, ref, statut),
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
                        .read(rappelsRepostProvider.notifier)
                        .effacer(article.id);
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
                Builder(
                  builder: (_) {
                    final rappel = rappelDeArticle(
                      ref.watch(rappelsRepostProvider),
                      article.id,
                    );
                    return ListTile(
                      key: const Key('action_planifier_repost'),
                      leading: const Icon(Icons.schedule_outlined),
                      title: const Text('Planifier un repost'),
                      subtitle: Text(
                        rappel == null
                            ? 'Demain, dans 3 ou 7 jours, ou date choisie'
                            : 'Rappel ${libelleEcheanceRappel(rappel.echeance, maintenant)} '
                                  '(${_formatDate.format(rappel.echeance)})',
                      ),
                      onTap: () {
                        Navigator.pop(contextFeuille);
                        _planifierRepost(context, ref);
                      },
                    );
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

  /// Planifie un rappel de repost (V15) : demain, dans 3 ou 7 jours,
  /// date choisie, ou annulation du rappel existant.
  Future<void> _planifierRepost(BuildContext context, WidgetRef ref) async {
    final maintenant = DateTime.now();
    final rappelExistant = rappelDeArticle(
      ref.read(rappelsRepostProvider),
      article.id,
    );
    final choix = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Reposter « ${article.nom} »…'),
        children: [
          SimpleDialogOption(
            key: const Key('rappel_demain'),
            onPressed: () => Navigator.pop(context, '1'),
            child: const Text('Demain'),
          ),
          SimpleDialogOption(
            key: const Key('rappel_3_jours'),
            onPressed: () => Navigator.pop(context, '3'),
            child: const Text('Dans 3 jours'),
          ),
          SimpleDialogOption(
            key: const Key('rappel_7_jours'),
            onPressed: () => Navigator.pop(context, '7'),
            child: const Text('Dans 7 jours'),
          ),
          SimpleDialogOption(
            key: const Key('rappel_date_choisie'),
            onPressed: () => Navigator.pop(context, 'date'),
            child: const Text('Choisir une date…'),
          ),
          if (rappelExistant != null)
            SimpleDialogOption(
              key: const Key('rappel_supprimer'),
              onPressed: () => Navigator.pop(context, 'annuler'),
              child: const Text('Annuler le rappel'),
            ),
        ],
      ),
    );
    if (choix == null || !context.mounted) return;
    if (choix == 'annuler') {
      await ref.read(rappelsRepostProvider.notifier).effacer(article.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rappel annulé pour « ${article.nom} ».')),
        );
      }
      return;
    }
    DateTime? echeance;
    if (choix == 'date') {
      echeance = await showDatePicker(
        context: context,
        initialDate: echeanceDansJours(maintenant, 3),
        firstDate: maintenant,
        lastDate: maintenant.add(const Duration(days: 365)),
        locale: const Locale('fr', 'FR'),
      );
      if (echeance == null) return;
    } else {
      echeance = echeanceDansJours(maintenant, int.parse(choix));
    }
    await ref
        .read(rappelsRepostProvider.notifier)
        .planifier(article.id, echeance);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Repost de « ${article.nom} » planifié '
            '${libelleEcheanceRappel(echeance, maintenant)} '
            '(${_formatDate.format(echeance)}).',
          ),
        ),
      );
    }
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
    // En campagne soldes active, le prix promo est pré-rempli (V17).
    final prixInitial =
        prixPromoArticle(
          ref.read(campagnesSoldesProvider),
          article.id,
          article.prixVenteVise,
          DateTime.now(),
        ) ??
        article.prixVenteVise;
    final prix = TextEditingController(
      text: prixInitial == null
          ? ''
          : prixInitial.toStringAsFixed(2).replaceAll('.', ','),
    );
    String? acheteurId;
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
              const SizedBox(height: AppTokens.espaceS),
              // Acheteur optionnel (V17) : liaison interne, jamais
              // sur le reçu partagé.
              ChoixContact(
                key: const Key('vente_acheteur'),
                type: TypeContact.acheteur,
                valeur: acheteurId,
                label: 'Acheteur (optionnel)',
                onSelected: (v) => setState(() => acheteurId = v),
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
      if (acheteurId != null) {
        await ref
            .read(liaisonsAcheteurProvider.notifier)
            .lier(article.id, acheteurId);
      }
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

/// Barre d'actions de la sélection multiple (V16) : rattacher les
/// articles cochés à une boutique en lot, ou les marquer repostés
/// en lot (vendus écartés). Visible uniquement en mode sélection.
class _BarreSelection extends ConsumerWidget {
  const _BarreSelection({
    required this.selection,
    required this.articlesVisibles,
    required this.onTermine,
    required this.onToutCocher,
  });

  /// Sélection déjà restreinte aux articles visibles.
  final Set<int> selection;
  final List<Article> articlesVisibles;
  final VoidCallback onTermine;

  /// « Tout cocher » / « Tout décocher » les articles visibles (V17).
  final VoidCallback onToutCocher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boutiques = ref.watch(boutiquesProvider);
    final repostables = articlesRepostablesEnLot(articlesVisibles, selection);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.espaceM,
          AppTokens.espaceS,
          AppTokens.espaceM,
          AppTokens.espaceM,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              selection.isEmpty
                  ? 'Cochez des articles pour agir en lot.'
                  : '${selection.length} article(s) coché(s)',
              key: const Key('selection_compteur'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                ActionChip(
                  key: const Key('selection_tout_cocher'),
                  avatar: const Icon(Icons.done_all_outlined, size: 18),
                  label: Text(
                    articlesVisibles.isNotEmpty &&
                            articlesVisibles.every(
                              (a) => selection.contains(a.id),
                            )
                        ? 'Tout décocher'
                        : 'Tout cocher',
                  ),
                  onPressed: articlesVisibles.isEmpty ? null : onToutCocher,
                ),
                ActionChip(
                  key: const Key('selection_campagne'),
                  avatar: const Icon(Icons.local_offer_outlined, size: 18),
                  label: const Text('Campagne soldes…'),
                  onPressed: selection.isEmpty
                      ? null
                      : () => context.go(
                          '/soldes?articles=${selection.join(',')}',
                        ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            Row(
              children: [
                Expanded(
                  child: PopupMenuButton<String?>(
                    key: const Key('selection_rattacher_boutique'),
                    enabled: selection.isNotEmpty,
                    tooltip: 'Rattacher à une boutique',
                    onSelected: (boutiqueId) =>
                        _rattacher(context, ref, boutiqueId),
                    itemBuilder: (context) => [
                      const PopupMenuItem<String?>(
                        value: null,
                        child: Text('Sans boutique'),
                      ),
                      for (final boutique in boutiques.boutiques)
                        PopupMenuItem<String?>(
                          value: boutique.id,
                          child: Text(boutique.nomAffiche),
                        ),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.storefront_outlined, size: 18),
                      label: const Text('Boutique…'),
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('selection_reposter'),
                    onPressed: repostables.isEmpty
                        ? null
                        : () => _reposter(context, ref, repostables),
                    icon: const Icon(Icons.refresh_outlined),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Reposter en lot', maxLines: 1),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rattacher(
    BuildContext context,
    WidgetRef ref,
    String? boutiqueId,
  ) async {
    final nombre = selection.length;
    await ref
        .read(articlesBoutiqueProvider.notifier)
        .rattacherEnLot(selection, boutiqueId);
    if (!context.mounted) return;
    final nom = boutiqueId == null
        ? 'Sans boutique'
        : ref
                  .read(boutiquesProvider)
                  .boutiques
                  .where((b) => b.id == boutiqueId)
                  .firstOrNull
                  ?.nomAffiche ??
              'Boutique';
    onTermine();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$nombre article(s) rattaché(s) : $nom.')),
    );
  }

  Future<void> _reposter(
    BuildContext context,
    WidgetRef ref,
    List<Article> repostables,
  ) async {
    await ref
        .read(repostsProvider.notifier)
        .marquerRepostesEnLot(repostables.map((a) => a.id));
    for (final article in repostables) {
      await ref.read(rappelsRepostProvider.notifier).effacer(article.id);
      await ref
          .read(journalArticleProvider.notifier)
          .enregistrer(
            articleId: article.id,
            type: TypeEvenementArticle.repost,
            detail: 'Annonce repostée (lot)',
          );
    }
    if (!context.mounted) return;
    onTermine();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${repostables.length} article(s) marqué(s) reposté(s).'),
      ),
    );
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

/// Rangée de filtres sur une seule ligne, défilante horizontalement et
/// alignée sur les marges de l'écran (les puces passent sous le bord).
class _RangeeDefilante extends StatelessWidget {
  const _RangeeDefilante({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.espaceM),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppTokens.espaceS),
            children[i],
          ],
        ],
      ),
    );
  }
}
