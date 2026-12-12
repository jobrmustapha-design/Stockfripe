import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../calcul/domain/prix_plancher.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/lots.dart';
import '../application/stats_providers.dart';
import '../domain/bilan_pro.dart';
import 'graphique_benefices.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Tableau de bord » : indicateurs clés et graphique des
/// bénéfices des 6 derniers mois.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statistiquesProvider);
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final tauxCotisations = ref.watch(cotisationsProvider).taux;
    final objectif = ref.watch(objectifMensuelProvider);
    final profils =
        ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final maintenant = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Tableau de bord')),
      body: SafeArea(
        child: stats.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (s) => ListView(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            children: [
              if (s.nombreVendus == 0)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceM),
                    child: Text(
                      'Aucune vente pour le moment : les indicateurs '
                      's’afficheront dès la première vente.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              _CarteHeros(
                beneficeMois: _formatEuros.format(s.beneficeMois),
                beneficeAnnee: _formatEuros.format(s.beneficeAnnee),
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_ca'),
                      titre: 'CA de l’année',
                      valeur: _formatEuros.format(s.chiffreAffairesAnnee),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_vendus'),
                      titre: 'Articles vendus',
                      valeur: '${s.nombreVendus}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_delai'),
                      titre: 'Délai moyen de vente',
                      valeur: s.delaiMoyenJours == null
                          ? '—'
                          : '${s.delaiMoyenJours!.round()} j',
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_valeur_stock'),
                      titre: 'Valeur du stock',
                      valeur: _formatEuros.format(s.valeurStock),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Bénéfices des 6 derniers mois',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.espaceM),
                  child: GraphiqueBenefices(
                    key: const Key('graphique_benefices'),
                    donnees: s.beneficesParMois,
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionObjectif(
                progression: progressionObjectif(
                  objectif: objectif,
                  beneficeMois: s.beneficeMois,
                  maintenant: maintenant,
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionCotisationsDac7(
                beneficeApres: beneficeApresCotisations(
                  ventes,
                  maintenant,
                  tauxCotisations,
                ),
                tauxCotisations: tauxCotisations,
                compteurs: compteursDac7(ventes, maintenant),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionParPlateforme(
                lignes: bilanParPlateforme(ventes, maintenant),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionDormant(
                resume: stockDormant(
                  articles,
                  maintenant,
                  plancherParArticle: (a) {
                    final profil = profils.firstWhere(
                      (pr) => pr.plateforme == a.plateforme,
                      orElse: () => const ProfilFrais(
                        plateforme: '',
                        pourcentage: 0,
                        fixe: 0,
                      ),
                    );
                    return prixPlancher(
                      prixAchat: a.prixAchat,
                      fraisEnvoi: a.fraisEnvoiEstime,
                      autresFrais: a.autresFrais,
                      profil: profil,
                      tauxCotisations: tauxCotisations,
                      cible: const CibleMarge.montant(0),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionLots(lots: resumerLots(articles, ventes)),
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Meilleures catégories',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              if (s.beneficesParCategorie.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.espaceM),
                    child: Text('Aucune catégorie vendue pour le moment.'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final c in s.beneficesParCategorie.take(3))
                        ListTile(
                          key: Key('categorie_${c.key}'),
                          title: Text(c.key),
                          trailing: Text(
                            '${c.value >= 0 ? '+' : ''}${_formatEuros.format(c.value)}',
                            style: TextStyle(
                              color: c.value >= 0
                                  ? AppTokens.vertSucces
                                  : AppTokens.rougeErreur,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte héros du Bilan : bénéfice du mois en très grand sur le dégradé
/// de marque, bénéfice de l'année en regard. Mêmes clés et textes
/// qu'avant la refonte (tests).
class _CarteHeros extends StatelessWidget {
  const _CarteHeros({required this.beneficeMois, required this.beneficeAnnee});

  final String beneficeMois;
  final String beneficeAnnee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: AppTokens.degradeMarque,
        borderRadius: BorderRadius.circular(AppTokens.rayonL),
        boxShadow: [
          BoxShadow(
            color: AppTokens.foretProfond.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTokens.espaceL),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bénéfice du mois',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTokens.creme.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: AppTokens.espaceXs),
                Text(
                  beneficeMois,
                  key: const Key('ind_benefice_mois'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppTokens.limeAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.espaceM),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Bénéfice de l’année',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTokens.creme.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: AppTokens.espaceXs),
              Text(
                beneficeAnnee,
                key: const Key('ind_benefice_annee'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppTokens.creme,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CarteIndicateur extends StatelessWidget {
  const _CarteIndicateur({
    required this.cle,
    required this.titre,
    required this.valeur,
  });

  final Key cle;
  final String titre;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppTokens.espaceXs),
            Text(valeur, key: cle, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

/// Objectif de bénéfice mensuel (étape 10) : progression et projection.
class _SectionObjectif extends StatelessWidget {
  const _SectionObjectif({required this.progression});

  final ProgressionObjectif progression;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Objectif du mois', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: progression.objectif <= 0
                ? const Text(
                    'Définissez un objectif de bénéfice mensuel dans '
                    'Réglages pour suivre votre progression ici.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_formatEuros.format(progression.beneficeMois)} '
                        'sur ${_formatEuros.format(progression.objectif)}',
                        key: const Key('objectif_progression'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      LinearProgressIndicator(
                        value: progression.progression.clamp(0, 1).toDouble(),
                        minHeight: 10,
                        borderRadius:
                            BorderRadius.circular(AppTokens.rayonS),
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      Text(
                        progression.atteint
                            ? 'Objectif atteint, bravo !'
                            : 'Reste ${_formatEuros.format(progression.reste)}'
                                ' · projection fin de mois : '
                                '${_formatEuros.format(progression.projectionFinDeMois)}',
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Bénéfice après cotisations et compteurs DAC7 (étape 10).
class _SectionCotisationsDac7 extends StatelessWidget {
  const _SectionCotisationsDac7({
    required this.beneficeApres,
    required this.tauxCotisations,
    required this.compteurs,
  });

  final double beneficeApres;
  final double tauxCotisations;
  final List<CompteurDac7> compteurs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Après cotisations et seuils DAC7',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bénéfice de l’année après cotisations estimées : '
                  '${_formatEuros.format(beneficeApres)}',
                  key: const Key('benefice_apres_cotisations'),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppTokens.espaceS),
                if (compteurs.isEmpty)
                  const Text('Aucune vente cette année.')
                else
                  for (final c in compteurs) ...[
                    Text(
                      '${c.plateforme} : ${c.nombreVentes} ventes / '
                      '$seuilDac7Ventes · '
                      '${_formatEuros.format(c.chiffreAffaires)} / '
                      '${_formatEuros.format(seuilDac7Ca)}',
                      key: Key('dac7_${c.plateforme}'),
                    ),
                    const SizedBox(height: AppTokens.espaceXs),
                    LinearProgressIndicator(
                      value: c.progressionMax.clamp(0, 1).toDouble(),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(AppTokens.rayonS),
                      color: c.seuilsDepasses || c.approche
                          ? AppTokens.ambreAvertissement
                          : null,
                    ),
                    if (c.seuilsDepasses)
                      const Text(
                        'Seuils DAC7 dépassés : la plateforme transmettra '
                        'probablement vos ventes à l’administration.',
                      )
                    else if (c.approche)
                      const Text(
                        'Vous approchez des seuils DAC7 (30 ventes et '
                        '2 000 €) sur cette plateforme.',
                      ),
                    const SizedBox(height: AppTokens.espaceS),
                  ],
                Text(
                  'Estimation indicative (cotisations à '
                  '${(tauxCotisations * 100).toStringAsFixed(1).replaceAll('.', ',')} % '
                  'du CA, réglable dans Réglages), pas un conseil fiscal.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bénéfice et CA par plateforme, année en cours (étape 10).
class _SectionParPlateforme extends StatelessWidget {
  const _SectionParPlateforme({required this.lignes});

  final List<BilanPlateforme> lignes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Par plateforme (année)', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: lignes.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(AppTokens.espaceM),
                  child: Text('Aucune vente cette année.'),
                )
              : Column(
                  children: [
                    for (final l in lignes)
                      ListTile(
                        key: Key('plateforme_${l.plateforme}'),
                        title: Text(l.plateforme),
                        subtitle: Text(
                          '${l.nombreVentes} ventes · CA '
                          '${_formatEuros.format(l.chiffreAffaires)}',
                        ),
                        trailing: Text(
                          '${l.benefice >= 0 ? '+' : ''}'
                          '${_formatEuros.format(l.benefice)}',
                          style: TextStyle(
                            color: l.benefice >= 0
                                ? AppTokens.vertSucces
                                : AppTokens.rougeErreur,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Stock dormant 30/60/90 jours et capital immobilisé (étape 10).
class _SectionDormant extends StatelessWidget {
  const _SectionDormant({required this.resume});

  final ResumeDormant resume;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Stock dormant', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: resume.articles.isEmpty
                ? const Text(
                    'Aucun article dormant : rien n’attend depuis plus '
                    'de 30 jours.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${resume.articles.length} article(s) depuis plus '
                        'de 30 jours · capital immobilisé : '
                        '${_formatEuros.format(resume.capitalImmobilise)}',
                        key: const Key('dormant_resume'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      for (final d in resume.articles.take(5))
                        ListTile(
                          key: Key('dormant_${d.article.id}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(d.article.nom),
                          subtitle: Text(
                            '${d.ageJours} jours en stock '
                            '(palier ${d.palierJours} j)'
                            '${d.prixSuggere == null ? '' : ' · baisse suggérée : ${_formatEuros.format(d.prixSuggere)}'}',
                          ),
                          trailing: Text(
                            _formatEuros.format(d.article.prixAchat),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Suivi des lots d'achat (étape 11) : coût, ventes, bénéfice réalisé
/// et marge potentielle restante, lot par lot.
class _SectionLots extends StatelessWidget {
  const _SectionLots({required this.lots});

  final List<ResumeLot> lots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lots d’achat', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        if (lots.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.espaceM),
              child: Text(
                'Aucun lot pour le moment : créez-en un depuis '
                'Stock → « Acheter un lot ».',
              ),
            ),
          )
        else
          for (final lot in lots)
            Card(
              key: Key('lot_${lot.nom}'),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lot.nom, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: AppTokens.espaceXs),
                    Text(
                      '${lot.nombreVendus}/${lot.nombreArticles} vendu(s) · '
                      '${lot.nombreRestants} restant(s) · '
                      'coût ${_formatEuros.format(lot.coutTotal)}',
                    ),
                    Text(
                      'CA réalisé '
                      '${_formatEuros.format(lot.chiffreAffairesRealise)} · '
                      'bénéfice ${_formatEuros.format(lot.beneficeRealise)} · '
                      'marge potentielle restante '
                      '${_formatEuros.format(lot.margePotentielleRestante)}',
                    ),
                    if (lot.rentabilise)
                      Text(
                        'Lot rentabilisé ✓',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTokens.vertSucces,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
