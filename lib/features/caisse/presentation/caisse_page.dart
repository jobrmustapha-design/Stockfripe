import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../compte/application/compte_providers.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../contacts/domain/contacts.dart';
import '../../contacts/presentation/choix_contact.dart';
import '../../partage/application/partage_providers.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../../partage/domain/journal_article.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/code_inventaire.dart';
import '../domain/caisse.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

enum _ModeRemise { aucune, pourcent, euros }

/// Caisse brocante (étape 25, V15) : panier de vente directe en main
/// propre. Recherche ou code SF pour ajouter les articles actifs,
/// prix négocié par ligne, remise globale, encaissement espèces
/// (monnaie à rendre) ou carte. La validation marque les articles
/// vendus au prix final réparti et propose le reçu global.
/// Annuler le panier n'a aucun effet sur le stock.
class CaissePage extends ConsumerStatefulWidget {
  const CaissePage({super.key});

  @override
  ConsumerState<CaissePage> createState() => _CaissePageState();
}

class _CaissePageState extends ConsumerState<CaissePage> {
  final _recherche = TextEditingController();
  final _remiseValeur = TextEditingController();
  final _recu = TextEditingController();
  final _prixLignes = <int, TextEditingController>{};
  List<LignePanier> _panier = const [];
  _ModeRemise _modeRemise = _ModeRemise.aucune;
  ModePaiementCaisse _paiement = ModePaiementCaisse.especes;
  bool _encaissementEnCours = false;

  /// Acheteur du panier (V16, optionnel) : lié à chaque vente
  /// encaissée pour les statistiques par contact.
  String? _acheteurId;

  @override
  void dispose() {
    _recherche.dispose();
    _remiseValeur.dispose();
    _recu.dispose();
    for (final c in _prixLignes.values) {
      c.dispose();
    }
    super.dispose();
  }

  RemiseCaisse get _remise {
    final valeur = parseMontant(_remiseValeur.text) ?? 0;
    return switch (_modeRemise) {
      _ModeRemise.aucune => const RemiseCaisse.aucune(),
      _ModeRemise.pourcent => RemiseCaisse.pourcent(valeur),
      _ModeRemise.euros => RemiseCaisse.euros(valeur),
    };
  }

  void _ajouter(Article article) {
    final nouveau = ajouterAuPanier(
      _panier,
      article,
      campagnes: ref.read(campagnesSoldesProvider),
    );
    if (identical(nouveau, _panier)) return;
    final ligne = nouveau.last;
    _prixLignes[article.id] = TextEditingController(
      text: ligne.prixNegocie.toStringAsFixed(2).replaceAll('.', ','),
    );
    setState(() => _panier = nouveau);
  }

  void _retirer(int articleId) {
    _prixLignes.remove(articleId)?.dispose();
    setState(() => _panier = retirerDuPanier(_panier, articleId));
  }

  void _viderPanier() {
    for (final c in _prixLignes.values) {
      c.dispose();
    }
    _prixLignes.clear();
    _remiseValeur.clear();
    _recu.clear();
    setState(() {
      _panier = const [];
      _modeRemise = _ModeRemise.aucune;
      _acheteurId = null;
    });
  }

  Future<void> _encaisser() async {
    if (_panier.isEmpty || _encaissementEnCours) return;
    final remise = _remise;
    final total = totalPanier(_panier, remise);
    final recu = parseMontant(_recu.text);
    if (_paiement == ModePaiementCaisse.especes &&
        recu != null &&
        monnaieARendre(total, recu) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Montant reçu insuffisant : il manque '
            '${_formatEuros.format(manqueAEncaisser(total, recu))}.',
          ),
        ),
      );
      return;
    }
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Encaisser ?'),
        content: Text(
          '${_panier.length} article(s) vendu(s) en main propre pour '
          '${_formatEuros.format(total)} '
          '(${_paiement.libelle.toLowerCase()}).\n\n'
          'Les articles passeront en « Vendu ».',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('caisse_confirmer_encaissement'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Encaisser'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !mounted) return;

    setState(() => _encaissementEnCours = true);
    final maintenant = DateTime.now();
    final prixFinaux = repartirRemise(_panier, remise);
    final texteRecu = texteRecuCaisse(
      boutique: ref.read(nomBoutiqueProvider),
      panier: _panier,
      remise: remise,
      paiement: _paiement,
      date: maintenant,
      recu: _paiement == ModePaiementCaisse.especes ? recu : null,
    );
    try {
      final base = ref.read(baseDeDonneesProvider);
      for (var i = 0; i < _panier.length; i++) {
        await base.marquerVendu(
          articleId: _panier[i].articleId,
          prixReel: prixFinaux[i],
          dateVente: maintenant,
          fraisReels: 0,
          plateforme: plateformeCaisse,
        );
        await ref
            .read(journalArticleProvider.notifier)
            .enregistrer(
              articleId: _panier[i].articleId,
              type: TypeEvenementArticle.vente,
              detail:
                  'Vendu ${_formatEuros.format(prixFinaux[i])} '
                  'en caisse (${_paiement.libelle.toLowerCase()})',
            );
        if (_acheteurId != null) {
          await ref
              .read(liaisonsAcheteurProvider.notifier)
              .lier(_panier[i].articleId, _acheteurId);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _encaissementEnCours = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Encaissement interrompu : vérifiez les ventes '
              'enregistrées avant de réessayer.',
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    _viderPanier();
    setState(() => _encaissementEnCours = false);
    await _afficherRecu(texteRecu, total);
  }

  Future<void> _afficherRecu(String texteRecu, double total) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Vente encaissée : ${_formatEuros.format(total)}'),
        content: SingleChildScrollView(
          child: SelectableText(texteRecu, key: const Key('caisse_recu_texte')),
        ),
        actions: [
          TextButton(
            key: const Key('caisse_recu_copier'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: texteRecu));
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Reçu copié.')));
              }
            },
            child: const Text('Copier'),
          ),
          FilledButton.icon(
            key: const Key('caisse_recu_partager'),
            onPressed: () async {
              try {
                await SharePlus.instance.share(
                  ShareParams(text: texteRecu, subject: 'Reçu de vente'),
                );
              } catch (_) {
                await Clipboard.setData(ClipboardData(text: texteRecu));
              }
            },
            icon: const Icon(Icons.share_outlined),
            label: const Text('Partager'),
          ),
          TextButton(
            key: const Key('caisse_recu_fermer'),
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final campagnes = ref.watch(campagnesSoldesProvider);
    final disponibles = articlesCaisseDisponibles(articles, _recherche.text);
    final idsPanier = {for (final l in _panier) l.articleId};
    final remise = _remise;
    final sousTotal = sousTotalPanier(_panier);
    final remiseMontant = montantRemise(sousTotal, remise);
    final total = totalPanier(_panier, remise);
    final recu = parseMontant(_recu.text);
    final monnaie = recu == null ? null : monnaieARendre(total, recu);

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Caisse')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            CarteHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total à encaisser',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    _formatEuros.format(total),
                    key: const Key('caisse_total'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppTokens.creme,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    _panier.isEmpty
                        ? 'Panier vide — ajoutez un article ci-dessous.'
                        : '${_panier.length} article(s) · sous-total '
                              '${_formatEuros.format(sousTotal)}'
                              '${remiseMontant > 0 ? ' · remise -${_formatEuros.format(remiseMontant)}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            if (_panier.isNotEmpty) ...[
              const TitreSection(titre: 'Panier'),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: Column(
                  children: [
                    for (final ligne in _panier) ...[
                      ListTile(
                        key: Key('caisse_ligne_${ligne.articleId}'),
                        title: Text(ligne.nom),
                        subtitle: Text(
                          '${ligne.code} · prix de départ '
                          '${_formatEuros.format(ligne.prixInitial)}'
                          '${ligne.enPromo ? ' · Soldes -${ligne.promoPourcentage} % : prix promo pré-rempli' : ''}',
                          key: ligne.enPromo
                              ? Key('caisse_promo_${ligne.articleId}')
                              : null,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 96,
                              child: TextField(
                                key: Key('caisse_prix_${ligne.articleId}'),
                                controller: _prixLignes[ligne.articleId],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Prix négocié',
                                  suffixText: '€',
                                  isDense: true,
                                ),
                                onChanged: (v) => setState(
                                  () => _panier = modifierPrixPanier(
                                    _panier,
                                    ligne.articleId,
                                    parseMontant(v) ?? 0,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              key: Key('caisse_retirer_${ligne.articleId}'),
                              tooltip: 'Retirer du panier',
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _retirer(ligne.articleId),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.espaceM),
              const TitreSection(titre: 'Remise et paiement'),
              const SizedBox(height: AppTokens.espaceS),
              SegmentedButton<_ModeRemise>(
                key: const Key('caisse_mode_remise'),
                segments: const [
                  ButtonSegment(
                    value: _ModeRemise.aucune,
                    label: Text('Sans remise'),
                  ),
                  ButtonSegment(
                    value: _ModeRemise.pourcent,
                    label: Text('Remise %'),
                  ),
                  ButtonSegment(
                    value: _ModeRemise.euros,
                    label: Text('Remise €'),
                  ),
                ],
                selected: {_modeRemise},
                onSelectionChanged: (choix) =>
                    setState(() => _modeRemise = choix.first),
              ),
              if (_modeRemise != _ModeRemise.aucune) ...[
                const SizedBox(height: AppTokens.espaceS),
                TextField(
                  key: const Key('caisse_remise_valeur'),
                  controller: _remiseValeur,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: _modeRemise == _ModeRemise.pourcent
                        ? 'Remise en pourcentage'
                        : 'Remise en euros',
                    suffixText: _modeRemise == _ModeRemise.pourcent ? '%' : '€',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: AppTokens.espaceS),
              SegmentedButton<ModePaiementCaisse>(
                key: const Key('caisse_paiement'),
                segments: const [
                  ButtonSegment(
                    value: ModePaiementCaisse.especes,
                    icon: Icon(Icons.payments_outlined),
                    label: Text('Espèces'),
                  ),
                  ButtonSegment(
                    value: ModePaiementCaisse.carte,
                    icon: Icon(Icons.credit_card_outlined),
                    label: Text('Carte'),
                  ),
                ],
                selected: {_paiement},
                onSelectionChanged: (choix) =>
                    setState(() => _paiement = choix.first),
              ),
              if (_paiement == ModePaiementCaisse.especes) ...[
                const SizedBox(height: AppTokens.espaceS),
                TextField(
                  key: const Key('caisse_recu_especes'),
                  controller: _recu,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Montant reçu',
                    suffixText: '€',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (recu != null) ...[
                  const SizedBox(height: AppTokens.espaceS),
                  Text(
                    monnaie != null
                        ? 'Monnaie à rendre : '
                              '${_formatEuros.format(monnaie)}'
                        : 'Il manque '
                              '${_formatEuros.format(manqueAEncaisser(total, recu))}',
                    key: const Key('caisse_monnaie'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: monnaie != null
                          ? AppTokens.vertSucces
                          : AppTokens.rougeErreur,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: AppTokens.espaceS),
              ChoixContact(
                key: const Key('caisse_acheteur'),
                type: TypeContact.acheteur,
                valeur: _acheteurId,
                label: 'Acheteur (optionnel)',
                onSelected: (v) => setState(() => _acheteurId = v),
              ),
              const SizedBox(height: AppTokens.espaceM),
              FilledButton.icon(
                key: const Key('caisse_encaisser'),
                onPressed: _encaissementEnCours ? null : _encaisser,
                icon: const Icon(Icons.point_of_sale_outlined),
                label: Text('Encaisser ${_formatEuros.format(total)}'),
              ),
              const SizedBox(height: AppTokens.espaceS),
              OutlinedButton.icon(
                key: const Key('caisse_annuler_panier'),
                onPressed: _viderPanier,
                icon: const Icon(Icons.remove_shopping_cart_outlined),
                label: const Text('Annuler le panier'),
              ),
              const SizedBox(height: AppTokens.espaceL),
            ],
            const TitreSection(titre: 'Ajouter un article'),
            const SizedBox(height: AppTokens.espaceS),
            TextField(
              key: const Key('caisse_recherche'),
              controller: _recherche,
              decoration: const InputDecoration(
                hintText: 'Rechercher un article ou un code SF-0001…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppTokens.espaceS),
            if (disponibles.isEmpty)
              const EtatVideIllustre(
                icone: Icons.point_of_sale_outlined,
                titre: 'Aucun article actif',
                message:
                    'Ajoutez des articles au stock pour les vendre '
                    'en caisse.',
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final article in disponibles.take(12)) ...[
                      ListTile(
                        key: Key('caisse_article_${article.id}'),
                        title: Text(article.nom),
                        subtitle: Builder(
                          builder: (context) {
                            final campagne = campagnePourArticle(
                              campagnes,
                              article.id,
                              DateTime.now(),
                            );
                            final promo = prixPromoArticle(
                              campagnes,
                              article.id,
                              article.prixVenteVise,
                              DateTime.now(),
                            );
                            return Text(
                              '${codeInventaire(article.id)} · '
                              '${article.categorie} · '
                              '${_formatEuros.format(promo ?? article.prixVenteVise ?? article.prixAchat)}'
                              '${promo != null && campagne != null ? ' (soldes -${campagne.pourcentage} %)' : ''}',
                            );
                          },
                        ),
                        trailing: idsPanier.contains(article.id)
                            ? const Icon(Icons.check_circle)
                            : const Icon(Icons.add_shopping_cart_outlined),
                        enabled: !idsPanier.contains(article.id),
                        onTap: () => _ajouter(article),
                      ),
                      const Divider(height: 1),
                    ],
                    if (disponibles.length > 12)
                      ListTile(
                        dense: true,
                        title: Text(
                          '… et ${disponibles.length - 12} autre(s) : '
                          'affinez la recherche.',
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
