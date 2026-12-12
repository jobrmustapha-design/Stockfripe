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
import '../../calcul/domain/calcul_marge.dart';
import '../../compte/application/boutiques_provider.dart';
import '../../compte/domain/articles_boutique.dart' show filtreSansBoutique;
import '../../compte/domain/boutiques.dart';
import '../application/depenses_boutique_provider.dart';
import '../application/depenses_provider.dart';
import '../domain/depense.dart';
import '../domain/depenses_boutique.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('d MMM yyyy', 'fr_FR');
final _formatMois = DateFormat('MMMM yyyy', 'fr_FR');

/// Mention « · Nom boutique » si la dépense est rattachée (V16).
String _nomBoutiqueDepense(
  int depenseId,
  DepensesBoutique mapping,
  EtatBoutiques boutiques,
) {
  final id = boutiqueDeDepense(mapping, depenseId, boutiques);
  if (id == null) return '';
  final nom = boutiques.boutiques
      .where((b) => b.id == id)
      .firstOrNull
      ?.nomAffiche;
  return nom == null ? '' : ' · $nom';
}

IconData _iconeCategorie(CategorieDepense categorie) => switch (categorie) {
  CategorieDepense.emballage => Icons.inventory_2_outlined,
  CategorieDepense.deplacement => Icons.directions_car_outlined,
  CategorieDepense.standBrocante => Icons.storefront_outlined,
  CategorieDepense.abonnement => Icons.workspace_premium_outlined,
  CategorieDepense.autre => Icons.receipt_long_outlined,
};

/// Écran « Dépenses » (étape 19, V9) : les frais annexes qui mangent
/// le bénéfice (emballage, déplacements, stand…), total du mois en
/// héros, ajout rapide, modification et suppression confirmée.
/// Depuis la V16, chaque dépense peut être rattachée à une boutique
/// et la liste se filtre par boutique.
class DepensesPage extends ConsumerStatefulWidget {
  const DepensesPage({super.key});

  @override
  ConsumerState<DepensesPage> createState() => _DepensesPageState();
}

class _DepensesPageState extends ConsumerState<DepensesPage> {
  /// Filtre boutique : null = toutes, [filtreSansBoutique] = non
  /// rattachées, sinon id de boutique.
  String? _filtreBoutique;

  @override
  Widget build(BuildContext context) {
    final depensesAsync = ref.watch(depensesProvider);
    final boutiques = ref.watch(boutiquesProvider);
    final mappingBoutique = ref.watch(depensesBoutiqueProvider);
    final maintenant = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tableau-de-bord'),
        ),
        title: const TitreMarque('Dépenses'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('bouton_ajouter_depense'),
        onPressed: () => _ouvrirFormulaire(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Dépense'),
      ),
      body: SafeArea(
        child: depensesAsync.when(
          loading: () => const SqueletteChargement(lignes: 5),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (depenses) {
            final visibles = filtrerDepensesParBoutique(
              depenses,
              mappingBoutique,
              boutiques,
              _filtreBoutique,
            );
            final totalMois = totalDepensesMois(visibles, maintenant);
            final parCategorie = totauxDepensesParCategorie(
              visibles,
              maintenant,
            );
            return ListView(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              children: [
                CarteHero(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dépenses de ${_formatMois.format(maintenant)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTokens.creme.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppTokens.espaceXs),
                      Text(
                        _formatEuros.format(totalMois),
                        key: const Key('depenses_total_mois'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: AppTokens.limeAccent),
                      ),
                      const SizedBox(height: AppTokens.espaceXs),
                      Text(
                        'Déduites de votre bénéfice du mois pour un '
                        'bénéfice net réel, visible au tableau de bord.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTokens.creme.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                if (parCategorie.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.espaceM),
                  Wrap(
                    spacing: AppTokens.espaceS,
                    runSpacing: AppTokens.espaceS,
                    children: [
                      for (final ligne in parCategorie)
                        Chip(
                          key: Key('depense_categorie_${ligne.categorie.code}'),
                          avatar: Icon(
                            _iconeCategorie(ligne.categorie),
                            size: 18,
                          ),
                          label: Text(
                            '${ligne.categorie.libelle} : '
                            '${_formatEuros.format(ligne.total)}',
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppTokens.espaceM),
                Wrap(
                  spacing: AppTokens.espaceS,
                  runSpacing: AppTokens.espaceS,
                  children: [
                    FilterChip(
                      key: const Key('filtre_depenses_toutes'),
                      label: const Text('Toutes les boutiques'),
                      selected: _filtreBoutique == null,
                      onSelected: (_) => setState(() => _filtreBoutique = null),
                    ),
                    FilterChip(
                      key: const Key('filtre_depenses_sans_boutique'),
                      label: const Text('Sans boutique'),
                      selected: _filtreBoutique == filtreSansBoutique,
                      onSelected: (_) => setState(
                        () => _filtreBoutique =
                            _filtreBoutique == filtreSansBoutique
                            ? null
                            : filtreSansBoutique,
                      ),
                    ),
                    for (final boutique in boutiques.boutiques)
                      FilterChip(
                        key: Key('filtre_depenses_${boutique.id}'),
                        label: Text(boutique.nomAffiche),
                        selected: _filtreBoutique == boutique.id,
                        onSelected: (_) => setState(
                          () => _filtreBoutique = _filtreBoutique == boutique.id
                              ? null
                              : boutique.id,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.espaceM),
                if (depenses.isEmpty)
                  EtatVideIllustre(
                    icone: Icons.receipt_long_outlined,
                    titre: 'Aucune dépense pour le moment',
                    message:
                        'Cartons, essence pour la brocante, stand, '
                        'abonnement… notez-les ici pour connaître votre '
                        'bénéfice net réel.',
                    actionLibelle: 'Ajouter une dépense',
                    onAction: () => _ouvrirFormulaire(context, ref),
                  )
                else if (visibles.isEmpty)
                  const EtatVideIllustre(
                    icone: Icons.filter_alt_off_outlined,
                    titre: 'Aucune dépense pour cette boutique',
                    message:
                        'Rattachez une dépense à cette boutique depuis '
                        'son formulaire, ou choisissez « Toutes les '
                        'boutiques ».',
                  )
                else
                  for (final depense in visibles)
                    Card(
                      key: Key('depense_${depense.id}'),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            _iconeCategorie(
                              CategorieDepense.depuisCode(depense.categorie),
                            ),
                          ),
                        ),
                        title: Text(depense.libelle),
                        subtitle: Text(
                          '${CategorieDepense.depuisCode(depense.categorie).libelle}'
                          ' · ${_formatDate.format(depense.date)}'
                          '${_nomBoutiqueDepense(depense.id, mappingBoutique, boutiques)}'
                          '${depense.note.trim().isEmpty ? '' : ' · ${depense.note.trim()}'}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '−${_formatEuros.format(depense.montant)}',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(color: AppTokens.rougeErreur),
                            ),
                            IconButton(
                              key: Key('depense_supprimer_${depense.id}'),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Supprimer',
                              onPressed: () =>
                                  _confirmerSuppression(context, ref, depense),
                            ),
                          ],
                        ),
                        onTap: () =>
                            _ouvrirFormulaire(context, ref, depense: depense),
                      ),
                    ),
                const SizedBox(height: 88),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmerSuppression(
    BuildContext context,
    WidgetRef ref,
    Depense depense,
  ) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette dépense ?'),
        content: Text(
          '« ${depense.libelle} » (${_formatEuros.format(depense.montant)}) '
          'sera supprimée définitivement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('depense_confirmer_suppression'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(baseDeDonneesProvider).supprimerDepense(depense.id);
      await ref
          .read(depensesBoutiqueProvider.notifier)
          .rattacher(depense.id, null);
    }
  }

  Future<void> _ouvrirFormulaire(
    BuildContext context,
    WidgetRef ref, {
    Depense? depense,
  }) async {
    final enregistree = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FormulaireDepense(depense: depense),
    );
    if ((enregistree ?? false) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            depense == null ? 'Dépense ajoutée.' : 'Dépense modifiée.',
          ),
        ),
      );
    }
  }
}

/// Formulaire d'ajout / modification d'une dépense (feuille modale).
class _FormulaireDepense extends ConsumerStatefulWidget {
  const _FormulaireDepense({this.depense});

  final Depense? depense;

  @override
  ConsumerState<_FormulaireDepense> createState() => _FormulaireDepenseState();
}

class _FormulaireDepenseState extends ConsumerState<_FormulaireDepense> {
  late final TextEditingController _libelle;
  late final TextEditingController _montant;
  late final TextEditingController _note;
  late DateTime _date;
  late CategorieDepense _categorie;

  /// Boutique rattachée (V16) : défaut boutique active à la
  /// création, rattachement existant en modification.
  String? _boutiqueId;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final d = widget.depense;
    _libelle = TextEditingController(text: d?.libelle ?? '');
    _montant = TextEditingController(
      text: d == null ? '' : d.montant.toStringAsFixed(2).replaceAll('.', ','),
    );
    _note = TextEditingController(text: d?.note ?? '');
    _date = d?.date ?? DateTime.now();
    _categorie = d == null
        ? CategorieDepense.emballage
        : CategorieDepense.depuisCode(d.categorie);
    _boutiqueId = d == null
        ? ref.read(boutiquesProvider).active.id
        : ref.read(depensesBoutiqueProvider)[d.id];
  }

  @override
  void dispose() {
    _libelle.dispose();
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final montant = parseMontant(_montant.text);
    final erreur = validerDepense(libelle: _libelle.text, montant: montant);
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }
    final base = ref.read(baseDeDonneesProvider);
    final existante = widget.depense;
    final boutiqueEffective =
        ref.read(boutiquesProvider).boutiques.any((b) => b.id == _boutiqueId)
        ? _boutiqueId
        : null;
    if (existante == null) {
      final id = await base.ajouterDepense(
        DepensesCompanion.insert(
          libelle: _libelle.text.trim(),
          montant: montant!,
          date: _date,
          categorie: Value(_categorie.code),
          note: Value(_note.text.trim()),
        ),
      );
      await ref
          .read(depensesBoutiqueProvider.notifier)
          .rattacher(id, boutiqueEffective);
    } else {
      await base.modifierDepense(
        DepensesCompanion(
          id: Value(existante.id),
          libelle: Value(_libelle.text.trim()),
          montant: Value(montant!),
          date: Value(_date),
          categorie: Value(_categorie.code),
          note: Value(_note.text.trim()),
          creeLe: Value(existante.creeLe),
        ),
      );
      await ref
          .read(depensesBoutiqueProvider.notifier)
          .rattacher(existante.id, boutiqueEffective);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppTokens.espaceM,
        right: AppTokens.espaceM,
        top: AppTokens.espaceM,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppTokens.espaceM,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.depense == null
                  ? 'Nouvelle dépense'
                  : 'Modifier la dépense',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_depense_libelle'),
              controller: _libelle,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Libellé',
                hintText: 'Ex. Cartons d’emballage',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('champ_depense_montant'),
                    controller: _montant,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Montant',
                      suffixText: '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('champ_depense_date'),
                    onPressed: () async {
                      final choisie = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (choisie != null) setState(() => _date = choisie);
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_formatDate.format(_date)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Catégorie', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                for (final categorie in CategorieDepense.values)
                  ChoiceChip(
                    key: Key('choix_categorie_${categorie.code}'),
                    avatar: Icon(_iconeCategorie(categorie), size: 18),
                    label: Text(categorie.libelle),
                    selected: _categorie == categorie,
                    onSelected: (_) => setState(() => _categorie = categorie),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Builder(
              builder: (context) {
                final boutiques = ref.watch(boutiquesProvider);
                final valeur =
                    boutiques.boutiques.any((b) => b.id == _boutiqueId)
                    ? _boutiqueId
                    : null;
                return DropdownButtonFormField<String?>(
                  key: const Key('depense_boutique'),
                  initialValue: valeur,
                  decoration: const InputDecoration(labelText: 'Boutique'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Sans boutique'),
                    ),
                    for (final boutique in boutiques.boutiques)
                      DropdownMenuItem<String?>(
                        value: boutique.id,
                        child: Text(boutique.nomAffiche),
                      ),
                  ],
                  onChanged: (v) => setState(() => _boutiqueId = v),
                );
              },
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_depense_note'),
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optionnel)'),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: AppTokens.espaceS),
              Text(
                _erreur!,
                key: const Key('depense_erreur'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTokens.rougeErreur,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppTokens.espaceL),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('depense_enregistrer'),
                    onPressed: _enregistrer,
                    icon: const Icon(Icons.check),
                    label: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
