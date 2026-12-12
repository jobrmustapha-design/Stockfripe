import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../domain/bilan_annuel.dart';
import 'graphique_benefices.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Mon année » (étape 20, V10) : bilan annuel complet,
/// navigation par année, graphique mensuel et partage.
class BilanAnnuelPage extends ConsumerStatefulWidget {
  const BilanAnnuelPage({super.key});

  @override
  ConsumerState<BilanAnnuelPage> createState() => _BilanAnnuelPageState();
}

class _BilanAnnuelPageState extends ConsumerState<BilanAnnuelPage> {
  int? _anneeChoisie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final depenses = ref.watch(depensesProvider).value ?? const [];
    final anneeCourante = DateTime.now().year;
    final annees = anneesDisponibles(
      ventes: ventes,
      depenses: depenses,
      anneeCourante: anneeCourante,
    );
    final annee = annees.contains(_anneeChoisie)
        ? _anneeChoisie!
        : anneeCourante;
    final bilan = calculerBilanAnnuel(
      ventes: ventes,
      depenses: depenses,
      annee: annee,
    );
    final indexAnnee = annees.indexOf(annee);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tableau-de-bord'),
        ),
        title: const TitreMarque('Mon année'),
        actions: [
          IconButton(
            key: const Key('bilan_annuel_partager'),
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Partager le bilan annuel',
            onPressed: bilan.estVide
                ? null
                : () => SharePlus.instance.share(
                    ShareParams(
                      text: texteBilanAnnuel(bilan),
                      subject: 'StockFripe — Mon année $annee',
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: const Key('bilan_annuel_precedent'),
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Année précédente',
                  onPressed: indexAnnee < annees.length - 1
                      ? () => setState(
                          () => _anneeChoisie = annees[indexAnnee + 1],
                        )
                      : null,
                ),
                Text(
                  '$annee',
                  key: const Key('bilan_annuel_annee'),
                  style: theme.textTheme.titleLarge,
                ),
                IconButton(
                  key: const Key('bilan_annuel_suivant'),
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Année suivante',
                  onPressed: indexAnnee > 0
                      ? () => setState(
                          () => _anneeChoisie = annees[indexAnnee - 1],
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            if (bilan.estVide)
              EtatVideIllustre(
                icone: Icons.emoji_events_outlined,
                titre: 'Aucune vente en $annee',
                message:
                    'Votre bilan annuel se remplira dès vos '
                    'premières ventes de l’année.',
                actionLibelle: 'Voir mon stock',
                onAction: () => context.go('/stock'),
              )
            else ...[
              CarteHero(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bénéfice net réel',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: AppTokens.limeAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    Text(
                      _formatEuros.format(bilan.beneficeNetReel),
                      key: const Key('bilan_annuel_net'),
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: AppTokens.creme,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '${bilan.articlesVendus} article(s) vendu(s) · '
                      'CA ${_formatEuros.format(bilan.chiffreAffaires)}',
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: AppTokens.creme,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.espaceM),
              Card(
                child: Column(
                  children: [
                    _LigneBilan(
                      libelle: 'Chiffre d’affaires',
                      valeur: _formatEuros.format(bilan.chiffreAffaires),
                    ),
                    const Divider(height: 1),
                    _LigneBilan(
                      libelle: 'Bénéfice des ventes',
                      valeur: _formatEuros.format(bilan.benefice),
                    ),
                    if (bilan.depenses > 0) ...[
                      const Divider(height: 1),
                      _LigneBilan(
                        libelle: 'Dépenses annexes',
                        valeur: '−${_formatEuros.format(bilan.depenses)}',
                      ),
                    ],
                    const Divider(height: 1),
                    _LigneBilan(
                      libelle: 'Articles vendus',
                      valeur: '${bilan.articlesVendus}',
                    ),
                    if (bilan.meilleurMois != null) ...[
                      const Divider(height: 1),
                      _LigneBilan(
                        libelle: 'Meilleur mois',
                        valeur: DateFormat(
                          'MMMM',
                          'fr_FR',
                        ).format(DateTime(annee, bilan.meilleurMois!)),
                      ),
                    ],
                    if (bilan.meilleureCategorie != null) ...[
                      const Divider(height: 1),
                      _LigneBilan(
                        libelle: 'Meilleure catégorie',
                        valeur:
                            '${bilan.meilleureCategorie!.key} · '
                            '${_formatEuros.format(bilan.meilleureCategorie!.value)}',
                      ),
                    ],
                    if (bilan.meilleurePlateforme != null) ...[
                      const Divider(height: 1),
                      _LigneBilan(
                        libelle: 'Meilleure plateforme',
                        valeur:
                            '${bilan.meilleurePlateforme!.key} · '
                            '${_formatEuros.format(bilan.meilleurePlateforme!.value)}',
                      ),
                    ],
                    if (bilan.meilleureSource != null) ...[
                      const Divider(height: 1),
                      _LigneBilan(
                        libelle: 'Meilleure source d’achat',
                        valeur:
                            '${bilan.meilleureSource!.key} · '
                            '${_formatEuros.format(bilan.meilleureSource!.value)}',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Bénéfices mois par mois',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: GraphiqueBenefices(
                    key: const Key('bilan_annuel_graphique'),
                    donnees: bilan.beneficesParMois,
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              FilledButton.icon(
                key: const Key('bilan_annuel_partager_bouton'),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    text: texteBilanAnnuel(bilan),
                    subject: 'StockFripe — Mon année $annee',
                  ),
                ),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Partager mon bilan annuel'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LigneBilan extends StatelessWidget {
  const _LigneBilan({required this.libelle, required this.valeur});

  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(libelle),
      trailing: Text(
        valeur,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
