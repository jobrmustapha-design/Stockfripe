import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../stock/application/stock_providers.dart';
import '../application/session_brocante_provider.dart';
import '../domain/session_brocante.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

const _categoriesRapides = [
  'Vêtements',
  'Chaussures',
  'Accessoires',
  'Électronique',
  'Maison',
  'Divers',
];

/// Mode brocante (étape 11) : session d'achat sur le terrain, saisie
/// ultra-rapide, budget et marge potentielle en direct. La session
/// est persistée : reprise possible après un redémarrage.
class BrocantePage extends ConsumerStatefulWidget {
  const BrocantePage({super.key});

  @override
  ConsumerState<BrocantePage> createState() => _BrocantePageState();
}

class _BrocantePageState extends ConsumerState<BrocantePage> {
  final _budget = TextEditingController();
  final _lieu = TextEditingController();
  final _nom = TextEditingController();
  final _prixAchat = TextEditingController();
  final _prixEstime = TextEditingController();
  String _categorie = 'Vêtements';
  SessionBrocante? _resumeFin;

  @override
  void initState() {
    super.initState();
    for (final c in [_nom, _prixAchat, _prixEstime]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_budget, _lieu, _nom, _prixAchat, _prixEstime]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _demarrer() async {
    setState(() => _resumeFin = null);
    await ref
        .read(sessionBrocanteProvider.notifier)
        .demarrer(
          budget: parseMontant(_budget.text) ?? 0,
          lieu: _lieu.text.trim().isEmpty ? 'Brocante' : _lieu.text.trim(),
        );
  }

  Future<void> _ajouterAuStock(SessionBrocante session) async {
    final nom = _nom.text.trim();
    final prixAchat = parseMontant(_prixAchat.text);
    if (nom.isEmpty || prixAchat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le nom et le prix d’achat sont obligatoires.'),
        ),
      );
      return;
    }
    final premium = ref.read(premiumProvider).value ?? false;
    final actifs = ref.read(nombreArticlesActifsProvider);
    if (!peutAjouterArticle(premium, actifs)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Plafond gratuit atteint (20 articles actifs). '
            'La session reste ouverte.',
          ),
          action: SnackBarAction(
            label: 'Premium',
            onPressed: () => context.go('/abonnement'),
          ),
        ),
      );
      return;
    }
    final prixEstime = parseMontant(_prixEstime.text) ?? 0;
    await ref
        .read(baseDeDonneesProvider)
        .ajouterArticle(
          ArticlesCompanion.insert(
            nom: nom,
            categorie: Value(_categorie),
            dateAchat: DateTime.now(),
            prixAchat: prixAchat,
            lieuAchat: Value(session.lieu),
            prixVenteVise: Value(prixEstime > 0 ? prixEstime : null),
          ),
        );
    await ref
        .read(sessionBrocanteProvider.notifier)
        .ajouterAchat(
          AchatBrocante(
            nom: nom,
            categorie: _categorie,
            prixAchat: prixAchat,
            prixVenteEstime: prixEstime,
          ),
        );
    if (!mounted) return;
    _nom.clear();
    _prixAchat.clear();
    _prixEstime.clear();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('« $nom » ajouté au stock.')));
  }

  Future<void> _terminer(SessionBrocante session) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminer la session ?'),
        content: Text(
          '${session.nombreArticles} article(s), '
          '${_formatEuros.format(session.depense)} dépensés, '
          'marge potentielle '
          '${_formatEuros.format(session.margePotentielleTotale)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuer'),
          ),
          FilledButton(
            key: const Key('brocante_confirmer_fin'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Terminer'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !mounted) return;
    final resume = await ref.read(sessionBrocanteProvider.notifier).terminer();
    if (mounted) setState(() => _resumeFin = resume);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionBrocanteProvider);
    return Scaffold(
      appBar: AppBar(
        title: const TitreMarque('Mode brocante'),
        actions: [
          IconButton(
            key: const Key('brocante_caisse'),
            icon: const Icon(Icons.point_of_sale_outlined),
            tooltip: 'Caisse brocante',
            onPressed: () => context.go('/caisse'),
          ),
        ],
      ),
      body: SafeArea(
        child: session == null
            ? _ecranDemarrage(context)
            : _ecranSession(context, session),
      ),
    );
  }

  Widget _ecranDemarrage(BuildContext context) {
    final resume = _resumeFin;
    return ListView(
      padding: const EdgeInsets.all(AppTokens.espaceM),
      children: [
        if (resume != null) ...[
          Card(
            key: const Key('brocante_resume_fin'),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session terminée — ${resume.lieu}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  Text(
                    '${resume.nombreArticles} article(s) acheté(s) · '
                    '${_formatEuros.format(resume.depense)} dépensés · '
                    'marge potentielle '
                    '${_formatEuros.format(resume.margePotentielleTotale)}'
                    '${resume.margePotentiellePourcent == null ? '' : ' (${resume.margePotentiellePourcent!.toStringAsFixed(0)} %)'}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.espaceL),
        ],
        const Text(
          'Sur le terrain, saisissez chaque achat en quelques secondes : '
          'marge potentielle instantanée, budget suivi en direct, '
          'articles ajoutés au stock au fil de l’eau.',
        ),
        const SizedBox(height: AppTokens.espaceL),
        TextField(
          key: const Key('brocante_lieu'),
          controller: _lieu,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Lieu (vide-grenier, brocante, boutique…)',
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
        TextField(
          key: const Key('brocante_budget'),
          controller: _budget,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget de la sortie (optionnel)',
            suffixText: '€',
          ),
        ),
        const SizedBox(height: AppTokens.espaceL),
        FilledButton.icon(
          key: const Key('brocante_demarrer'),
          onPressed: _demarrer,
          icon: const Icon(Icons.storefront_outlined),
          label: const Text('Démarrer la session'),
        ),
      ],
    );
  }

  Widget _ecranSession(BuildContext context, SessionBrocante session) {
    final theme = Theme.of(context);
    final prixAchat = parseMontant(_prixAchat.text) ?? 0;
    final prixEstime = parseMontant(_prixEstime.text) ?? 0;
    final marge = prixEstime > 0 ? prixEstime - prixAchat : null;
    final restant = session.budgetRestant;

    return ListView(
      padding: const EdgeInsets.all(AppTokens.espaceM),
      children: [
        Card(
          color: session.budgetDepasse
              ? AppTokens.rougeErreur.withValues(alpha: 0.12)
              : null,
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Session — ${session.lieu}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppTokens.espaceS),
                Text(
                  '${session.nombreArticles} article(s) · '
                  'dépensé ${_formatEuros.format(session.depense)}'
                  '${restant == null ? '' : ' · budget restant ${_formatEuros.format(restant)}'}',
                ),
                Text(
                  'Marge potentielle : '
                  '${_formatEuros.format(session.margePotentielleTotale)}',
                ),
                if (session.budgetDepasse)
                  Text(
                    'Budget dépassé !',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTokens.rougeErreur,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.espaceL),
        TextField(
          key: const Key('brocante_nom'),
          controller: _nom,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nom de l’article'),
        ),
        const SizedBox(height: AppTokens.espaceM),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('brocante_prix_achat'),
                controller: _prixAchat,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Prix d’achat',
                  suffixText: '€',
                ),
              ),
            ),
            const SizedBox(width: AppTokens.espaceM),
            Expanded(
              child: TextField(
                key: const Key('brocante_prix_estime'),
                controller: _prixEstime,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Revente estimée',
                  suffixText: '€',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.espaceS),
        if (marge != null)
          Text(
            'Marge potentielle : ${_formatEuros.format(marge)}'
            '${prixEstime > 0 ? ' (${(marge / prixEstime * 100).toStringAsFixed(0)} % du prix de vente)' : ''}',
            key: const Key('brocante_marge_instantanee'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: marge >= 0 ? AppTokens.vertSucces : AppTokens.rougeErreur,
              fontWeight: FontWeight.w700,
            ),
          ),
        const SizedBox(height: AppTokens.espaceM),
        Wrap(
          spacing: AppTokens.espaceS,
          children: [
            for (final categorie in _categoriesRapides)
              ChoiceChip(
                key: Key('brocante_categorie_$categorie'),
                label: Text(categorie),
                selected: _categorie == categorie,
                onSelected: (_) => setState(() => _categorie = categorie),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.espaceL),
        FilledButton.icon(
          key: const Key('brocante_ajouter'),
          onPressed: () => _ajouterAuStock(session),
          icon: const Icon(Icons.add_shopping_cart_outlined),
          label: const Text('Ajouter au stock'),
        ),
        const SizedBox(height: AppTokens.espaceL),
        if (session.achats.isNotEmpty) ...[
          Text('Achats de la session', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppTokens.espaceS),
          for (final achat in session.achats.reversed)
            Card(
              child: ListTile(
                title: Text(achat.nom),
                subtitle: Text(
                  '${achat.categorie} · marge potentielle '
                  '${_formatEuros.format(achat.margePotentielle)}',
                ),
                trailing: Text(_formatEuros.format(achat.prixAchat)),
              ),
            ),
          const SizedBox(height: AppTokens.espaceL),
        ],
        OutlinedButton.icon(
          key: const Key('brocante_terminer'),
          onPressed: () => _terminer(session),
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Terminer la session'),
        ),
      ],
    );
  }
}
