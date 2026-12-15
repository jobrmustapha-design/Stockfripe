import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../compte/application/compte_providers.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../depenses/domain/depense.dart';
import '../../notifications/presentation/notifications_page.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../calcul/domain/prix_plancher.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../stock/application/reposts_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../../stock/domain/lots.dart';
import '../application/stats_providers.dart';
import 'graphiques_pro.dart';
import 'section_performance.dart';
import '../domain/bilan_pro.dart';
import '../domain/comparateur_periodes.dart';
import '../domain/objectif_annuel.dart';
import '../domain/defis_hebdo.dart';
import '../domain/prevision_tresorerie.dart';
import '../domain/insights.dart';
import '../domain/rentabilite_sources.dart';
import '../domain/stats_avancees.dart';
import 'graphique_benefices.dart';
import 'section_comparateur.dart';
import 'section_defis.dart';
import 'section_objectif_annuel.dart';
import 'section_prevision.dart';
import 'section_sources.dart';
import 'section_statistiques.dart';
import 'widgets_animes.dart';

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
    final objectifAnnuel = ref.watch(objectifAnnuelProvider);
    final profils = ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final maintenant = DateTime.now();
    final reposts = ref.watch(repostsProvider);
    final depenses = ref.watch(depensesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const TitreMarque('Tableau de bord'),
        actions: const [ClocheNotifications()],
      ),
      body: SafeArea(
        child: stats.when(
          loading: () => const SqueletteChargement(lignes: 6, hauteurLigne: 96),
          error: (erreur, _) => Center(child: Text('Erreur : $erreur')),
          data: (s) => ListView(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            children: [
              if (s.nombreVendus == 0) ...[
                const _CartePremiersPas(),
                const SizedBox(height: AppTokens.espaceM),
              ],
              ApparitionEchelonnee(
                index: 0,
                child: _CarteHeros(
                  beneficeMois: s.beneficeMois,
                  beneficeAnnee: s.beneficeAnnee,
                  tendance: tendanceMois(ventes, maintenant),
                  beneficeMoisApresCotisations:
                      s.beneficeMois -
                      ventes
                              .where(
                                (v) =>
                                    v.vente.dateVente.year == maintenant.year &&
                                    v.vente.dateVente.month == maintenant.month,
                              )
                              .fold<double>(0, (t, v) => t + v.vente.prixReel) *
                          tauxCotisations,
                ),
              ),
              const SizedBox(height: AppTokens.espaceM),
              Row(
                children: [
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_ca'),
                      icone: Icons.payments_outlined,
                      titre: 'CA de l’année',
                      valeurEuros: s.chiffreAffairesAnnee,
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_vendus'),
                      icone: Icons.shopping_bag_outlined,
                      titre: 'Articles vendus',
                      valeurEntier: s.nombreVendus,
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
                      icone: Icons.schedule,
                      titre: 'Délai moyen de vente',
                      valeur: s.delaiMoyenJours == null ? '—' : null,
                      valeurEntier: s.delaiMoyenJours?.round(),
                      suffixeEntier: ' j',
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: _CarteIndicateur(
                      cle: const Key('ind_valeur_stock'),
                      icone: Icons.inventory_2_outlined,
                      titre: 'Valeur du stock',
                      valeurEuros: s.valeurStock,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceM),
              _CarteBeneficeNetReel(
                beneficeNetReel: beneficeNetReelMois(
                  beneficeVentesMois: s.beneficeMois,
                  depenses: depenses,
                  maintenant: maintenant,
                ),
                depensesMois: totalDepensesMois(depenses, maintenant),
              ),
              // Après les indicateurs clés : le résumé reste en haut de page,
              // l'analyse par période vient ensuite.
              const SizedBox(height: AppTokens.espaceL),
              ApparitionEchelonnee(
                index: 1,
                child: SectionPerformance(
                  ventes: ventes,
                  maintenant: maintenant,
                ),
              ),
              const TitreSection(titre: 'Bénéfices des 6 derniers mois'),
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
              ApparitionEchelonnee(
                index: 2,
                child: _SectionInsights(
                  insights: genererInsights(
                    ventes: ventes,
                    articles: articles,
                    maintenant: maintenant,
                    objectifMensuel: objectif,
                    reposts: reposts,
                  ),
                  score: scoreSanteStock(
                    ventes: ventes,
                    articles: articles,
                    maintenant: maintenant,
                    reposts: reposts,
                  ),
                  onRapport: () => _partagerRapport(
                    context,
                    ref,
                    ventes: ventes,
                    articles: articles,
                    maintenant: maintenant,
                    tauxCotisations: tauxCotisations,
                    objectifMensuel: objectif,
                    depenses: depenses,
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
                  reposts: reposts,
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
              SectionStatistiques(
                stats: calculerStatsAvancees(ventes, articles),
              ),
              const SizedBox(height: AppTokens.espaceL),
              SectionSources(
                sources: calculerRentabiliteSources(articles, ventes),
              ),
              const SizedBox(height: AppTokens.espaceL),
              SectionDefis(
                defis: genererDefisSemaine(
                  ventes: ventes,
                  articles: articles,
                  maintenant: maintenant,
                  reposts: reposts,
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              SectionPrevision(
                prevision: calculerPrevisionTresorerie(
                  articles: articles,
                  ventes: ventes,
                  profils: profils,
                  tauxCotisations: tauxCotisations,
                  maintenant: maintenant,
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              SectionComparateur(
                comparaisons: calculerComparaisonsPeriodes(
                  ventes: ventes,
                  depenses: depenses,
                  maintenant: maintenant,
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              SectionObjectifAnnuel(
                progression: progressionObjectifAnnuel(
                  objectif: objectifAnnuel,
                  ventes: ventes,
                  depenses: depenses,
                  maintenant: maintenant,
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              Card(
                child: ListTile(
                  key: const Key('tuile_calendrier'),
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Calendrier des ventes'),
                  subtitle: const Text(
                    'Vos ventes jour par jour, bénéfice quotidien',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/calendrier'),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: ListTile(
                  key: const Key('tuile_bilan_annuel'),
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: const Text('Mon année'),
                  subtitle: const Text(
                    'Bilan annuel complet, meilleur mois, partage',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/bilan-annuel'),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: ListTile(
                  key: const Key('tuile_carte_bilan'),
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Carte bilan du mois'),
                  subtitle: const Text(
                    'Image signature à partager : CA, net réel, objectif',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/carte-bilan'),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: ListTile(
                  key: const Key('tuile_rapport_pdf'),
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: const Text('Rapport mensuel PDF'),
                  subtitle: const Text(
                    'Synthèse, ventes, dépenses, DAC7 indicatif',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/rapport-pdf'),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: ListTile(
                  key: const Key('tuile_trophees'),
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: const Text('Mes trophées'),
                  subtitle: const Text('Badges débloqués par vos jalons réels'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/trophees'),
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
              _SectionLots(lots: resumerLots(articles, ventes)),
            ],
          ),
        ),
      ),
    );
  }
}

extension _RapportMensuel on DashboardPage {
  Future<void> _partagerRapport(
    BuildContext context,
    WidgetRef ref, {
    required List<VenteAvecArticle> ventes,
    required List<Article> articles,
    required DateTime maintenant,
    required double tauxCotisations,
    required double objectifMensuel,
    List<Depense> depenses = const [],
  }) async {
    final rapport = rapportMensuelTexte(
      ventes: ventes,
      articles: articles,
      maintenant: maintenant,
      tauxCotisations: tauxCotisations,
      objectifMensuel: objectifMensuel,
      nomBoutique: ref.read(nomBoutiqueProvider),
      depenses: depenses,
    );
    try {
      await SharePlus.instance.share(
        ShareParams(text: rapport, subject: 'Rapport mensuel Margeo'),
      );
    } catch (_) {
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Rapport mensuel'),
            content: SingleChildScrollView(child: SelectableText(rapport)),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: rapport));
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Copier'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ],
          ),
        );
      }
    }
  }
}

/// Carte héros du Bilan : bénéfice du mois en très grand sur le dégradé
/// de marque, bénéfice de l'année en regard. Mêmes clés et textes
/// qu'avant la refonte (tests).
class _CarteHeros extends StatelessWidget {
  const _CarteHeros({
    required this.beneficeMois,
    required this.beneficeAnnee,
    required this.tendance,
    required this.beneficeMoisApresCotisations,
  });

  final double beneficeMois;
  final double beneficeAnnee;
  final TendanceMois tendance;
  final double beneficeMoisApresCotisations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hausse = tendance.enHausse;
    final baisse = tendance.enBaisse;
    return Container(
      decoration: BoxDecoration(
        gradient: AppTokens.degradeSignature,
        borderRadius: BorderRadius.circular(AppTokens.rayonXl),
        border: Border.all(
          color: AppTokens.cyanElectrique.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTokens.foretProfond.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTokens.espaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    CompteurEurosAnime(
                      valeur: beneficeMois,
                      cleTexte: const Key('ind_benefice_mois'),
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
                  CompteurEurosAnime(
                    valeur: beneficeAnnee,
                    cleTexte: const Key('ind_benefice_annee'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppTokens.creme,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppTokens.espaceM),
          Wrap(
            spacing: AppTokens.espaceS,
            runSpacing: AppTokens.espaceS,
            children: [
              _PastilleHeros(
                icone: hausse
                    ? Icons.trending_up
                    : baisse
                    ? Icons.trending_down
                    : Icons.trending_flat,
                texte: tendance.stable
                    ? 'Stable vs mois précédent'
                    : '${hausse ? '↑' : '↓'} '
                          '${_formatEuros.format(tendance.ecartEuros.abs())} '
                          'vs mois précédent'
                          '${tendance.ecartPourcent == null ? '' : ' (${tendance.ecartPourcent! >= 0 ? '+' : ''}${(tendance.ecartPourcent! * 100).round()} %)'}',
                couleur: baisse
                    ? AppTokens.rougeSurHeros
                    : AppTokens.limeAccent,
              ),
              _PastilleHeros(
                icone: Icons.account_balance_wallet_outlined,
                texte:
                    'Après cotisations estimées : '
                    '${_formatEuros.format(beneficeMoisApresCotisations)}',
                couleur: AppTokens.creme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PastilleHeros extends StatelessWidget {
  const _PastilleHeros({
    required this.icone,
    required this.texte,
    required this.couleur,
  });

  final IconData icone;
  final String texte;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.espaceM,
        vertical: AppTokens.espaceS,
      ),
      decoration: BoxDecoration(
        // Fond sombre : contraste AA (≥ 6,2) pour le cyan, le rouge clair
        // et la crème, même sur le bout indigo clair du dégradé (avec
        // l'ancien fond crème à 12 %, le cyan tombait à 2,3 et le rouge à 1,5).
        color: AppTokens.foretProfond.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTokens.creme.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 18, color: couleur),
          const SizedBox(width: AppTokens.espaceS),
          Flexible(
            child: Text(
              texte,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: couleur, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bénéfice net réel du mois (étape 19, V9) : bénéfice des ventes
/// moins les dépenses annexes du mois. Tap = écran Dépenses.
class _CarteBeneficeNetReel extends StatelessWidget {
  const _CarteBeneficeNetReel({
    required this.beneficeNetReel,
    required this.depensesMois,
  });

  final double beneficeNetReel;
  final double depensesMois;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        key: const Key('tuile_benefice_net_reel'),
        leading: const Icon(Icons.receipt_long_outlined),
        title: const Text('Bénéfice net réel du mois'),
        subtitle: Text(
          depensesMois > 0
              ? 'Après ${_formatEuros.format(depensesMois)} de dépenses '
                    'annexes ce mois-ci'
              : 'Aucune dépense annexe ce mois-ci : touchez pour en '
                    'ajouter (emballage, déplacements…)',
        ),
        trailing: Text(
          _formatEuros.format(beneficeNetReel),
          key: const Key('ind_benefice_net_reel'),
          style: theme.textTheme.titleSmall?.copyWith(
            color: beneficeNetReel >= 0
                ? CouleursMetier.de(context).succes
                : CouleursMetier.de(context).danger,
          ),
        ),
        onTap: () => context.go('/depenses'),
      ),
    );
  }
}

class _CarteIndicateur extends StatelessWidget {
  const _CarteIndicateur({
    required this.cle,
    required this.icone,
    required this.titre,
    this.valeur,
    this.valeurEuros,
    this.valeurEntier,
    this.suffixeEntier = '',
  });

  final Key cle;
  final IconData icone;
  final String titre;
  final String? valeur;
  final double? valeurEuros;
  final int? valeurEntier;
  final String suffixeEntier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(
                    titre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            if (valeurEuros != null)
              CompteurEurosAnime(
                valeur: valeurEuros!,
                cleTexte: cle,
                style: style,
              )
            else if (valeurEntier != null)
              CompteurEntierAnime(
                valeur: valeurEntier!,
                cleTexte: cle,
                suffixe: suffixeEntier,
                style: style,
              )
            else
              Text(valeur ?? '—', key: cle, style: style),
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
                      Row(
                        children: [
                          AnneauAnime(
                            progression: progression.progression,
                            texteCentre:
                                '${(progression.progression.clamp(0, 1) * 100).round()} %',
                            taille: 76,
                          ),
                          const SizedBox(width: AppTokens.espaceM),
                          Expanded(
                            child: JaugeAnimee(
                              progression: progression.progression,
                            ),
                          ),
                        ],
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
                    Row(
                      children: [
                        BadgePlateformeParNom(nom: c.plateforme, taille: 28),
                        const SizedBox(width: AppTokens.espaceS),
                        Expanded(
                          child: Text(
                            '${c.plateforme} : ${c.nombreVentes} ventes / '
                            '$seuilDac7Ventes · '
                            '${_formatEuros.format(c.chiffreAffaires)} / '
                            '${_formatEuros.format(seuilDac7Ca)}',
                            key: Key('dac7_${c.plateforme}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.espaceXs),
                    JaugeAnimee(
                      progression: c.progressionMax,
                      hauteur: 8,
                      couleur: c.seuilsDepasses || c.approche
                          ? CouleursMetier.de(context).alerte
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

/// Bénéfice et CA par plateforme, année en cours (étape 10), avec un
/// anneau de répartition du chiffre d'affaires.
class _SectionParPlateforme extends StatelessWidget {
  const _SectionParPlateforme({required this.lignes});

  final List<BilanPlateforme> lignes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final totalCa = lignes.fold<double>(0, (t, l) => t + l.chiffreAffaires);
    final classees = [...lignes]
      ..sort((a, b) => b.chiffreAffaires.compareTo(a.chiffreAffaires));
    final tranches = regrouperTranches(
      [
        for (var i = 0; i < classees.length; i++)
          TrancheDonut(
            libelle: classees[i].plateforme,
            valeur: classees[i].chiffreAffaires,
            couleur: couleurs.palette[i % couleurs.palette.length],
          ),
      ],
      maximum: 5,
      couleurAutres: theme.colorScheme.onSurface.withValues(alpha: 0.55),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TitreSection(titre: 'Par plateforme (année)'),
        Card(
          child: lignes.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(AppTokens.espaceM),
                  child: Text('Aucune vente cette année.'),
                )
              : Column(
                  children: [
                    if (totalCa > 0) ...[
                      Padding(
                        padding: const EdgeInsets.all(AppTokens.espaceM),
                        child: DonutRepartition(
                          key: const Key('donut_plateformes'),
                          tranches: tranches,
                          titreCentre: _formatEuros.format(totalCa),
                          sousTitreCentre: 'CA année',
                        ),
                      ),
                      const Divider(),
                    ],
                    for (final l in lignes)
                      ListTile(
                        key: Key('plateforme_${l.plateforme}'),
                        leading: BadgePlateformeParNom(nom: l.plateforme),
                        title: Text(l.plateforme),
                        subtitle: Text(
                          '${l.nombreVentes} ventes · CA '
                          '${_formatEuros.format(l.chiffreAffaires)}',
                        ),
                        trailing: Text(
                          '${l.benefice >= 0 ? '+' : ''}'
                          '${_formatEuros.format(l.benefice)}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: l.benefice >= 0
                                ? couleurs.succes
                                : couleurs.danger,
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
                          color: CouleursMetier.de(context).succes,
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

/// Insights automatiques et score de santé du stock (étape 12, V3) :
/// conseils calculés localement, règles transparentes, rapport mensuel
/// partageable.
class _SectionInsights extends StatelessWidget {
  const _SectionInsights({
    required this.insights,
    required this.score,
    required this.onRapport,
  });

  final List<Insight> insights;
  final ScoreSanteStock score;
  final VoidCallback onRapport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final couleurScore = switch (score.score) {
      >= 80 => couleurs.succes,
      >= 60 => theme.colorScheme.primary,
      >= 40 => couleurs.alerte,
      _ => couleurs.danger,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Vos insights', style: theme.textTheme.titleSmall),
            ),
            TextButton.icon(
              key: const Key('rapport_mensuel'),
              onPressed: onRapport,
              icon: const Icon(Icons.share_outlined),
              label: const Text('Rapport du mois'),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Row(
              children: [
                AnneauAnime(
                  progression: score.score / 100,
                  texteCentre: '${score.score}',
                  couleur: couleurScore,
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Score de santé du stock : ${score.libelle}',
                        key: const Key('score_sante_stock'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.espaceXs),
                      for (final detail in score.details)
                        Text(detail, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.espaceS),
        if (insights.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.espaceM),
              child: Text(
                'Vos premiers conseils apparaîtront dès vos premières '
                'ventes : tendance, catégories qui rapportent, rotation '
                'et alertes de stock dormant.',
              ),
            ),
          )
        else
          for (var i = 0; i < insights.length; i++) ...[
            ApparitionEchelonnee(
              index: i + 1,
              child: Card(
                child: ListTile(
                  leading: Icon(
                    switch (insights[i].type) {
                      TypeInsight.positif => Icons.trending_up,
                      TypeInsight.attention => Icons.warning_amber_outlined,
                      TypeInsight.info => Icons.lightbulb_outline,
                    },
                    color: switch (insights[i].type) {
                      TypeInsight.positif => CouleursMetier.de(context).succes,
                      TypeInsight.attention => CouleursMetier.de(
                        context,
                      ).alerte,
                      TypeInsight.info => theme.colorScheme.primary,
                    },
                  ),
                  title: Text(insights[i].titre),
                  subtitle: Text(insights[i].detail),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
          ],
      ],
    );
  }
}

/// Carte d'accueil d'un bilan encore vide : au lieu d'une simple phrase,
/// trois actions pour démarrer (calculer, ajouter un article, encaisser).
class _CartePremiersPas extends StatelessWidget {
  const _CartePremiersPas();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('premiers_pas'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aucune vente pour le moment : les indicateurs '
              's’afficheront dès la première vente.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTokens.espaceM),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                ActionChip(
                  key: const Key('premiers_pas_calcul'),
                  avatar: const Icon(Icons.calculate_outlined, size: 18),
                  label: const Text('Calculer une marge'),
                  onPressed: () => context.go('/'),
                ),
                ActionChip(
                  key: const Key('premiers_pas_article'),
                  avatar: const Icon(Icons.add_box_outlined, size: 18),
                  label: const Text('Ajouter un article'),
                  onPressed: () => context.go('/stock/nouveau'),
                ),
                ActionChip(
                  key: const Key('premiers_pas_caisse'),
                  avatar: const Icon(Icons.point_of_sale_outlined, size: 18),
                  label: const Text('Encaisser une vente'),
                  onPressed: () => context.go('/caisse'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
