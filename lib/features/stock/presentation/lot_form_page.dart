import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../../abonnement/domain/abonnement.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../application/stock_providers.dart';
import '../domain/lots.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

class _LigneLot {
  final nom = TextEditingController();
  final categorie = TextEditingController(text: 'Divers');
  final prixVise = TextEditingController();

  void dispose() {
    nom.dispose();
    categorie.dispose();
    prixVise.dispose();
  }
}

/// Achat en lot (étape 11) : un prix total réparti entre les articles
/// (égalitaire ou proportionnel au prix visé), créés en une fois dans
/// le stock. Regroupement sans migration via `lieuAchat`
/// « Lot : nom » (voir domain/lots.dart).
class LotFormPage extends ConsumerStatefulWidget {
  const LotFormPage({super.key});

  @override
  ConsumerState<LotFormPage> createState() => _LotFormPageState();
}

class _LotFormPageState extends ConsumerState<LotFormPage> {
  final _nomLot = TextEditingController();
  final _prixTotal = TextEditingController();
  final _lieu = TextEditingController();
  final _lignes = <_LigneLot>[_LigneLot(), _LigneLot()];
  DateTime _dateAchat = DateTime.now();
  ModeRepartitionLot _mode = ModeRepartitionLot.egalitaire;

  @override
  void initState() {
    super.initState();
    _prixTotal.addListener(() => setState(() {}));
    for (final ligne in _lignes) {
      ligne.prixVise.addListener(() => setState(() {}));
      ligne.nom.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _nomLot.dispose();
    _prixTotal.dispose();
    _lieu.dispose();
    for (final ligne in _lignes) {
      ligne.dispose();
    }
    super.dispose();
  }

  void _ajouterLigne() {
    final ligne = _LigneLot();
    ligne.prixVise.addListener(() => setState(() {}));
    ligne.nom.addListener(() => setState(() {}));
    setState(() => _lignes.add(ligne));
  }

  void _retirerLigne(int index) {
    if (_lignes.length <= 1) return;
    setState(() => _lignes.removeAt(index).dispose());
  }

  List<_LigneLot> get _lignesRemplies => [
    for (final l in _lignes)
      if (l.nom.text.trim().isNotEmpty) l,
  ];

  List<double> get _couts {
    final lignes = _lignesRemplies;
    return repartirPrixLot(
      prixTotal: parseMontant(_prixTotal.text) ?? 0,
      prixVenteVises: [for (final l in lignes) parseMontant(l.prixVise.text)],
      mode: _mode,
    );
  }

  Future<void> _creer() async {
    final nomLot = _nomLot.text.trim();
    final prixTotal = parseMontant(_prixTotal.text);
    final lignes = _lignesRemplies;
    if (nomLot.isEmpty ||
        prixTotal == null ||
        prixTotal <= 0 ||
        lignes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nom du lot, prix total et au moins un article sont requis.',
          ),
        ),
      );
      return;
    }
    final premium = ref.read(premiumProvider).value ?? false;
    final actifs = ref.read(nombreArticlesActifsProvider);
    var nombreACreer = lignes.length;
    if (!premium && actifs + lignes.length > plafondArticlesGratuits) {
      final places = plafondArticlesGratuits - actifs;
      final choix = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Plafond gratuit'),
          content: Text(
            'Le lot compte ${lignes.length} articles, mais il ne reste '
            'que $places place(s) gratuite(s) sur '
            '$plafondArticlesGratuits articles actifs.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'annuler'),
              child: const Text('Annuler'),
            ),
            if (places > 0)
              TextButton(
                key: const Key('lot_creer_partiel'),
                onPressed: () => Navigator.pop(context, 'partiel'),
                child: Text('Créer les $places premiers'),
              ),
            FilledButton(
              key: const Key('lot_voir_premium'),
              onPressed: () => Navigator.pop(context, 'premium'),
              child: const Text('Voir Premium'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choix == 'premium') {
        context.go('/abonnement');
        return;
      }
      if (choix != 'partiel') return;
      nombreACreer = places;
    }
    // Répartition recalculée sur les seuls articles créés : la somme
    // des coûts reste égale au prix du lot.
    final lignesCreees = lignes.take(nombreACreer).toList();
    final couts = repartirPrixLot(
      prixTotal: prixTotal,
      prixVenteVises: [
        for (final l in lignesCreees) parseMontant(l.prixVise.text),
      ],
      mode: _mode,
    );
    final base = ref.read(baseDeDonneesProvider);
    for (var i = 0; i < lignesCreees.length; i++) {
      final ligne = lignesCreees[i];
      await base.ajouterArticle(
        ArticlesCompanion.insert(
          nom: ligne.nom.text.trim(),
          categorie: Value(
            ligne.categorie.text.trim().isEmpty
                ? 'Divers'
                : ligne.categorie.text.trim(),
          ),
          dateAchat: _dateAchat,
          prixAchat: couts[i],
          lieuAchat: Value(lieuAchatLot(nomLot, lieu: _lieu.text)),
          prixVenteVise: Value(parseMontant(ligne.prixVise.text)),
        ),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Lot « $nomLot » créé : ${lignesCreees.length} article(s) '
          'pour ${_formatEuros.format(prixTotal)}.',
        ),
      ),
    );
    context.go('/stock');
  }

  @override
  Widget build(BuildContext context) {
    final lignes = _lignesRemplies;
    final couts = _couts;
    return Scaffold(
      appBar: AppBar(title: const Text('Acheter un lot')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            TextField(
              key: const Key('lot_nom'),
              controller: _nomLot,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nom du lot (ex. Sac de vêtements Zara)',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('lot_prix_total'),
                    controller: _prixTotal,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Prix total du lot',
                      suffixText: '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: TextField(
                    key: const Key('lot_lieu'),
                    controller: _lieu,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Lieu d’achat (optionnel)',
                    ),
                  ),
                ),
              ],
            ),
            ListTile(
              key: const Key('lot_date'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Date d’achat'),
              subtitle: Text(_formatDate.format(_dateAchat)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final choisie = await showDatePicker(
                  context: context,
                  initialDate: _dateAchat,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  locale: const Locale('fr', 'FR'),
                );
                if (choisie != null) setState(() => _dateAchat = choisie);
              },
            ),
            const SizedBox(height: AppTokens.espaceS),
            Text(
              'Répartition du prix entre les articles',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTokens.espaceS),
            SegmentedButton<ModeRepartitionLot>(
              key: const Key('lot_mode'),
              segments: [
                for (final mode in ModeRepartitionLot.values)
                  ButtonSegment(value: mode, label: Text(mode.libelle)),
              ],
              selected: {_mode},
              onSelectionChanged: (choix) =>
                  setState(() => _mode = choix.first),
            ),
            const SizedBox(height: AppTokens.espaceL),
            Text(
              'Articles du lot',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            for (var i = 0; i < _lignes.length; i++) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: Key('lot_article_nom_$i'),
                              controller: _lignes[i].nom,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: 'Article ${i + 1}',
                              ),
                            ),
                          ),
                          IconButton(
                            key: Key('lot_retirer_$i'),
                            tooltip: 'Retirer cet article',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: _lignes.length <= 1
                                ? null
                                : () => _retirerLigne(i),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: Key('lot_article_categorie_$i'),
                              controller: _lignes[i].categorie,
                              decoration: const InputDecoration(
                                labelText: 'Catégorie',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTokens.espaceM),
                          Expanded(
                            child: TextField(
                              key: Key('lot_article_vise_$i'),
                              controller: _lignes[i].prixVise,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Prix de revente visé',
                                suffixText: '€',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
            ],
            OutlinedButton.icon(
              key: const Key('lot_ajouter_ligne'),
              onPressed: _ajouterLigne,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un article au lot'),
            ),
            const SizedBox(height: AppTokens.espaceL),
            if (lignes.isNotEmpty && couts.isNotEmpty)
              Card(
                key: const Key('lot_apercu_couts'),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coût par article',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      for (var i = 0; i < lignes.length; i++)
                        Text(
                          '${lignes[i].nom.text.trim()} : '
                          '${_formatEuros.format(couts[i])}',
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppTokens.espaceL),
            FilledButton.icon(
              key: const Key('lot_creer'),
              onPressed: _creer,
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Créer le lot dans le stock'),
            ),
          ],
        ),
      ),
    );
  }
}
