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
import '../application/promotions_providers.dart';
import '../domain/campagnes_soldes.dart';

final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Soldes » (étape 27, V17) : campagnes de remise sur une
/// sélection d'articles actifs, pendant une fenêtre de dates.
/// Le prix promo s'affiche sur les cartes du stock et dans
/// l'annonce générée ; à la fin de la campagne, le badge disparaît
/// tout seul (le prix visé n'est jamais modifié). Un article dans
/// plusieurs campagnes actives suit la plus récemment créée.
class CampagnesPage extends ConsumerStatefulWidget {
  const CampagnesPage({super.key, this.articlesPreselectionnes = const {}});

  /// Articles cochés d'avance (depuis la sélection du stock) :
  /// le formulaire de création s'ouvre alors directement.
  final Set<int> articlesPreselectionnes;

  @override
  ConsumerState<CampagnesPage> createState() => _CampagnesPageState();
}

class _CampagnesPageState extends ConsumerState<CampagnesPage> {
  @override
  void initState() {
    super.initState();
    if (widget.articlesPreselectionnes.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _nouvelleCampagne(context, widget.articlesPreselectionnes);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maintenant = DateTime.now();
    final campagnes = trierCampagnes(
      ref.watch(campagnesSoldesProvider),
      maintenant,
    );
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final parId = {for (final a in articles) a.id: a};

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/stock'),
        ),
        title: const TitreMarque('Soldes'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('bouton_nouvelle_campagne'),
        onPressed: () => _nouvelleCampagne(context, const {}),
        icon: const Icon(Icons.local_offer_outlined),
        label: const Text('Campagne'),
      ),
      body: SafeArea(
        child: campagnes.isEmpty
            ? EtatVideIllustre(
                icone: Icons.local_offer_outlined,
                titre: 'Aucune campagne soldes',
                message:
                    'Créez une remise temporaire sur une sélection '
                    'd’articles : le prix promo s’affiche dans le '
                    'stock et dans vos annonces, puis disparaît tout '
                    'seul à la date de fin.',
                actionLibelle: 'Créer une campagne',
                onAction: () => _nouvelleCampagne(context, const {}),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.espaceM,
                  AppTokens.espaceM,
                  AppTokens.espaceM,
                  96,
                ),
                children: [
                  for (final statut in StatutCampagne.values)
                    if (campagnes.any(
                      (c) => statutCampagne(c, maintenant) == statut,
                    )) ...[
                      TitreSection(
                        titre: switch (statut) {
                          StatutCampagne.active => 'En cours',
                          StatutCampagne.aVenir => 'À venir',
                          StatutCampagne.terminee => 'Terminées',
                        },
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      for (final campagne in campagnes.where(
                        (c) => statutCampagne(c, maintenant) == statut,
                      ))
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTokens.espaceS,
                          ),
                          child: _CarteCampagne(
                            campagne: campagne,
                            statut: statut,
                            articles: [
                              for (final id in campagne.articleIds)
                                if (parId[id] != null) parId[id]!,
                            ],
                            onSupprimer: () => _supprimer(context, campagne),
                          ),
                        ),
                      const SizedBox(height: AppTokens.espaceM),
                    ],
                  Text(
                    'Un article dans plusieurs campagnes actives suit '
                    'la plus récemment créée. Le prix visé n’est '
                    'jamais modifié : seul l’affichage promo change.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _supprimer(BuildContext context, CampagneSoldes campagne) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette campagne ?'),
        content: Text(
          '« ${campagne.nom} » (-${campagne.pourcentage} %) sera '
          'supprimée. Les prix visés des articles ne changent pas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirmer_suppression_campagne'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if ((confirme ?? false) && context.mounted) {
      await ref.read(campagnesSoldesProvider.notifier).supprimer(campagne.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Campagne « ${campagne.nom} » supprimée.')),
        );
      }
    }
  }

  Future<void> _nouvelleCampagne(
    BuildContext context,
    Set<int> preselection,
  ) async {
    final creee = await showDialog<bool>(
      context: context,
      builder: (context) => _FormulaireCampagne(preselection: preselection),
    );
    if ((creee ?? false) && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Campagne soldes créée.')));
    }
  }
}

class _CarteCampagne extends StatelessWidget {
  const _CarteCampagne({
    required this.campagne,
    required this.statut,
    required this.articles,
    required this.onSupprimer,
  });

  final CampagneSoldes campagne;
  final StatutCampagne statut;
  final List<Article> articles;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = switch (statut) {
      StatutCampagne.active => theme.colorScheme.primary,
      StatutCampagne.aVenir => AppTokens.ambreAvertissement,
      StatutCampagne.terminee => theme.colorScheme.onSurfaceVariant,
    };
    return Card(
      key: Key('campagne_${campagne.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.espaceS,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: couleur.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppTokens.rayonS),
                  ),
                  child: Text(
                    '-${campagne.pourcentage} %',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: couleur,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(campagne.nom, style: theme.textTheme.titleSmall),
                ),
                Text(
                  statut.libelle,
                  key: Key('campagne_statut_${campagne.id}'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: couleur,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  key: Key('campagne_supprimer_${campagne.id}'),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Supprimer la campagne',
                  onPressed: onSupprimer,
                ),
              ],
            ),
            Text(
              'Du ${_formatDate.format(campagne.dateDebut)} au '
              '${_formatDate.format(campagne.dateFin)} · '
              '${campagne.articleIds.length} article(s)',
              style: theme.textTheme.bodySmall,
            ),
            if (articles.isNotEmpty) ...[
              const SizedBox(height: AppTokens.espaceS),
              for (final article in articles.take(5))
                Text(
                  '• ${article.nom}'
                  '${article.prixVenteVise == null ? '' : ' : '
                            '${_formatEuros.format(article.prixVenteVise)} → '
                            '${_formatEuros.format(prixPromo(article.prixVenteVise!, campagne.pourcentage))}'}',
                  style: theme.textTheme.bodySmall,
                ),
              if (articles.length > 5)
                Text(
                  '… et ${articles.length - 5} autre(s)',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Formulaire de création : nom, remise, dates, articles actifs
/// cochés (présélection depuis le stock possible).
class _FormulaireCampagne extends ConsumerStatefulWidget {
  const _FormulaireCampagne({required this.preselection});

  final Set<int> preselection;

  @override
  ConsumerState<_FormulaireCampagne> createState() =>
      _FormulaireCampagneState();
}

class _FormulaireCampagneState extends ConsumerState<_FormulaireCampagne> {
  final _nom = TextEditingController();
  final _pourcentage = TextEditingController(text: '20');
  late DateTime _debut;
  late DateTime _fin;
  late Set<int> _selection;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final maintenant = DateTime.now();
    _debut = jourSeul(maintenant);
    _fin = jourSeul(maintenant.add(const Duration(days: 14)));
    _selection = {...widget.preselection};
  }

  @override
  void dispose() {
    _nom.dispose();
    _pourcentage.dispose();
    super.dispose();
  }

  Future<void> _choisirDate({required bool debut}) async {
    final choisie = await showDatePicker(
      context: context,
      initialDate: debut ? _debut : _fin,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      locale: const Locale('fr', 'FR'),
    );
    if (choisie != null) {
      setState(() {
        if (debut) {
          _debut = jourSeul(choisie);
          if (_fin.isBefore(_debut)) _fin = _debut;
        } else {
          _fin = jourSeul(choisie);
        }
      });
    }
  }

  Future<void> _creer() async {
    final pourcentage = int.tryParse(_pourcentage.text.trim());
    final erreur = validerCampagne(
      nom: _nom.text,
      pourcentage: pourcentage,
      dateDebut: _debut,
      dateFin: _fin,
      articleIds: _selection,
    );
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }
    final id = await ref
        .read(campagnesSoldesProvider.notifier)
        .creer(
          nom: _nom.text,
          pourcentage: pourcentage!,
          dateDebut: _debut,
          dateFin: _fin,
          articleIds: _selection,
        );
    if (mounted) Navigator.pop(context, id != null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final actifs = [
      for (final a in articles)
        if (a.statut != StatutArticle.vendu.code) a,
    ];
    return AlertDialog(
      title: const Text('Nouvelle campagne soldes'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('champ_campagne_nom'),
                controller: _nom,
                decoration: const InputDecoration(
                  labelText: 'Nom de la campagne',
                  hintText: 'Soldes d’hiver, Vide-dressing…',
                ),
              ),
              const SizedBox(height: AppTokens.espaceM),
              TextField(
                key: const Key('champ_campagne_pourcentage'),
                controller: _pourcentage,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Remise',
                  suffixText: '%',
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              Wrap(
                spacing: AppTokens.espaceS,
                children: [
                  for (final pct in [10, 20, 30, 50])
                    ChoiceChip(
                      key: Key('campagne_pct_$pct'),
                      label: Text('-$pct %'),
                      selected: _pourcentage.text.trim() == '$pct',
                      onSelected: (_) =>
                          setState(() => _pourcentage.text = '$pct'),
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('campagne_date_debut'),
                      onPressed: () => _choisirDate(debut: true),
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        'Début\n${_formatDate.format(_debut)}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('campagne_date_fin'),
                      onPressed: () => _choisirDate(debut: false),
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        'Fin\n${_formatDate.format(_fin)}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              Text(
                'Articles en soldes (${_selection.length} coché(s))',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (actifs.isEmpty)
                Text(
                  'Aucun article actif : ajoutez d’abord des articles '
                  'au stock.',
                  style: theme.textTheme.bodySmall,
                )
              else
                for (final article in actifs)
                  CheckboxListTile(
                    key: Key('campagne_article_${article.id}'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: _selection.contains(article.id),
                    title: Text(article.nom),
                    subtitle: Text(
                      '${codeInventaire(article.id)}'
                      '${article.prixVenteVise == null ? ' · prix visé non renseigné' : ' · ${_formatEuros.format(article.prixVenteVise)}'}',
                    ),
                    onChanged: (coche) => setState(() {
                      if (coche ?? false) {
                        _selection.add(article.id);
                      } else {
                        _selection.remove(article.id);
                      }
                    }),
                  ),
              if (_erreur != null) ...[
                const SizedBox(height: AppTokens.espaceS),
                Text(
                  _erreur!,
                  key: const Key('campagne_erreur'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: const Key('confirmer_campagne'),
          onPressed: _creer,
          child: const Text('Créer la campagne'),
        ),
      ],
    );
  }
}
