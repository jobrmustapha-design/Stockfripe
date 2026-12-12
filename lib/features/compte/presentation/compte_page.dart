import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../../accomplissements/application/accomplissements_providers.dart';
import '../../abonnement/domain/abonnement.dart';
import '../../calcul/domain/calcul_marge.dart' show parseMontant;
import '../../dashboard/application/stats_providers.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../promotions/domain/objectifs_boutique.dart';
import '../../depenses/application/depenses_boutique_provider.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../reglages/domain/export_csv.dart';
import '../../stock/application/stock_providers.dart';
import '../application/articles_boutique_provider.dart';
import '../application/boutiques_provider.dart';
import '../application/compte_providers.dart';
import '../domain/articles_boutique.dart';
import '../domain/boutiques.dart';
import '../application/sauvegarde_auto_provider.dart';
import '../domain/sauvegarde.dart';
import '../domain/sauvegarde_auto.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Version affichée dans Mon compte (alignée sur pubspec.yaml).
const versionApplication = '3.0.0';

/// Écran « Mon compte » (étape 12, V3) : profil 100 % local.
///
/// Positionnement assumé : pas de compte en ligne, pas de mot de passe,
/// aucune donnée envoyée. Le « compte » est votre boutique, sur votre
/// appareil, avec sauvegarde JSON à vous.
class ComptePage extends ConsumerWidget {
  const ComptePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final nom = ref.watch(nomBoutiqueProvider);
    final boutiques = ref.watch(boutiquesProvider);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final stats = ref.watch(statistiquesProvider).value;
    final premium = ref.watch(premiumProvider).value ?? false;
    final cotisations = ref.watch(cotisationsProvider);
    final objectif = ref.watch(objectifMensuelProvider);
    final actifs = articles
        .where((a) => a.statut != StatutArticle.vendu.code)
        .length;
    final sauvegardeProtegee = ref.watch(sauvegardeProtegeeProvider);
    final maintenant = DateTime.now();
    final rappelExport = doitRappelerExport(
      dernierExportManuel: sauvegardeProtegee.dateExportManuel,
      maintenant: maintenant,
      aDesDonnees: articles.isNotEmpty,
      rappelMasqueLe: sauvegardeProtegee.rappelMasqueLe,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Mon compte'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppTokens.degradeMarque,
                borderRadius: BorderRadius.circular(AppTokens.rayonL),
              ),
              padding: const EdgeInsets.all(AppTokens.espaceL),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTokens.limeAccent,
                      border: Border.all(color: AppTokens.creme, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initialesBoutique(nom),
                      key: const Key('compte_initiales'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppTokens.foretProfond,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom.trim().isEmpty ? 'Ma boutique' : nom,
                          key: const Key('compte_nom_affiche'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppTokens.creme,
                          ),
                        ),
                        const SizedBox(height: AppTokens.espaceXs),
                        Text(
                          'Compte local · aucune donnée envoyée, '
                          'pas de mot de passe',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTokens.creme.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('compte_modifier_nom'),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppTokens.creme,
                    ),
                    tooltip: 'Nom de la boutique',
                    onPressed: () => _modifierNom(context, ref, nom),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Mes boutiques', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  for (final boutique in boutiques.boutiques) ...[
                    ListTile(
                      key: Key('boutique_${boutique.id}'),
                      leading: CircleAvatar(
                        backgroundColor: Color(boutique.couleur),
                        child: Text(
                          initialesBoutique(boutique.nom),
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      title: Text(boutique.nomAffiche),
                      subtitle: Text(
                        [
                          if (boutique.ville.isNotEmpty) boutique.ville,
                          if (boutique.id == boutiques.active.id)
                            'Boutique active (reçu, carte bilan, rapport)',
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (boutique.id == boutiques.active.id)
                            const Icon(Icons.check_circle),
                          PopupMenuButton<String>(
                            key: Key('boutique_menu_${boutique.id}'),
                            onSelected: (choix) {
                              if (choix == 'modifier') {
                                _modifierBoutique(context, ref, boutique);
                              } else if (choix == 'supprimer') {
                                _supprimerBoutique(context, ref, boutique);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'modifier',
                                child: Text('Modifier'),
                              ),
                              PopupMenuItem(
                                value: 'supprimer',
                                enabled: boutiques.boutiques.length > 1,
                                child: const Text('Supprimer'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      onTap: () => ref
                          .read(boutiquesProvider.notifier)
                          .activer(boutique.id),
                    ),
                    const Divider(height: 1),
                  ],
                  ListTile(
                    key: const Key('boutique_ajouter'),
                    leading: const Icon(Icons.add_business_outlined),
                    title: const Text('Ajouter une boutique'),
                    subtitle: const Text(
                      'Un autre nom pour vos reçus et rapports, '
                      'toujours 100 % local',
                    ),
                    onTap: () => _modifierBoutique(context, ref, null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Par boutique', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              key: const Key('stats_boutiques'),
              child: Column(
                children: [
                  for (final stat in statsParBoutique(
                    articles: articles,
                    ventes: ventes,
                    mapping: ref.watch(articlesBoutiqueProvider),
                    boutiques: boutiques,
                    depenses: ref.watch(depensesProvider).value ?? const [],
                    mappingDepenses: ref.watch(depensesBoutiqueProvider),
                  )) ...[
                    ListTile(
                      key: Key('stats_boutique_${stat.boutiqueId ?? 'sans'}'),
                      leading: const Icon(Icons.storefront_outlined),
                      title: Text(stat.nom),
                      subtitle: Text(
                        '${stat.articles} article(s) · '
                        '${stat.actifs} en stock · '
                        '${stat.ventes} vente(s)'
                        '${stat.depenses > 0 ? ' · dépenses '
                                  '${_formatEuros.format(stat.depenses)} · '
                                  'net ${_formatEuros.format(stat.beneficeApresDepenses)}' : ''}',
                      ),
                      trailing: Text(
                        _formatEuros.format(stat.benefice),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (stat.boutiqueId != null)
                      _ObjectifBoutiqueLigne(
                        stat: stat,
                        progression: progressionObjectifBoutique(
                          objectifs: ref.watch(objectifsBoutiqueProvider),
                          boutiqueId: stat.boutiqueId!,
                          ventes: ventes,
                          mapping: ref.watch(articlesBoutiqueProvider),
                          boutiques: boutiques,
                          maintenant: maintenant,
                        ),
                        onModifier: () =>
                            _modifierObjectifBoutique(context, ref, stat),
                      ),
                    const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Mon activité', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: const Text('Articles'),
                    trailing: Text(
                      '${articles.length} au total · $actifs actif(s)',
                      key: const Key('compte_articles'),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sell_outlined),
                    title: const Text('Ventes'),
                    trailing: Text('${ventes.length}'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.trending_up),
                    title: const Text('Bénéfice de l’année'),
                    trailing: Text(
                      _formatEuros.format(stats?.beneficeAnnee ?? 0),
                      key: const Key('compte_benefice_annee'),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_activite'),
                    leading: const Icon(Icons.history_outlined),
                    title: const Text('Journal d’activité'),
                    subtitle: const Text(
                      'Ajouts, ventes, reposts et lots, jour par jour',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/activite'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Mon profil de revendeur', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  ListTile(
                    key: const Key('compte_statut_fiscal'),
                    leading: const Icon(Icons.account_balance_outlined),
                    title: const Text('Statut et cotisations'),
                    subtitle: Text(
                      '${cotisations.statut.libelle} · '
                      '${(cotisations.taux * 100).toStringAsFixed(1).replaceAll('.', ',')} % du CA',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/reglages'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_objectif'),
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Objectif mensuel'),
                    subtitle: Text(
                      objectif > 0
                          ? '${_formatEuros.format(objectif)} de bénéfice '
                                'par mois'
                          : 'Aucun objectif défini',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/reglages'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_abonnement'),
                    leading: Icon(
                      Icons.workspace_premium_outlined,
                      color: premium ? AppTokens.dorePremium : null,
                    ),
                    title: Text(premium ? 'Premium actif' : 'Version gratuite'),
                    subtitle: Text(
                      premium
                          ? 'Articles illimités'
                          : '$actifs / $plafondArticlesGratuits articles '
                                'actifs',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/abonnement/gerer'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_plateformes'),
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('Mes plateformes'),
                    subtitle: const Text(
                      'Badges, frais et plateformes personnalisées',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/plateformes'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_notifications'),
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Notifications'),
                    subtitle: const Text(
                      'Alertes locales et réglages par type',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/notifications'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_contacts'),
                    leading: const Icon(Icons.contacts_outlined),
                    title: const Text('Contacts'),
                    subtitle: const Text(
                      'Acheteurs et fournisseurs, statistiques par contact',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/contacts'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_soldes'),
                    leading: const Icon(Icons.local_offer_outlined),
                    title: const Text('Soldes'),
                    subtitle: const Text(
                      'Campagnes de remise sur une sélection d’articles',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/soldes'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_trophees'),
                    leading: const Icon(Icons.emoji_events_outlined),
                    title: const Text('Mes trophées'),
                    subtitle: const Text(
                      'Badges débloqués par vos jalons réels',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/trophees'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_nouveautes'),
                    leading: Badge(
                      key: const Key('compte_nouveautes_badge'),
                      isLabelVisible: ref.watch(badgeNouveautesProvider),
                      child: const Icon(Icons.new_releases_outlined),
                    ),
                    title: const Text('Nouveautés'),
                    subtitle: const Text('Ce qui a changé, de la 2.0 à la 3.0'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/nouveautes'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Mes données', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            if (rappelExport) ...[
              Card(
                key: const Key('compte_rappel_export'),
                color: theme.colorScheme.secondaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Pensez à exporter votre sauvegarde'),
                  subtitle: Text(
                    sauvegardeProtegee.dateExportManuel == null
                        ? 'Vos données vivent sur cet appareil : un export '
                              'JSON les met à l’abri.'
                        : 'Dernier export '
                              '${libelleDateSauvegarde(sauvegardeProtegee.dateExportManuel, maintenant)}.',
                  ),
                  trailing: IconButton(
                    key: const Key('compte_rappel_masquer'),
                    tooltip: 'Masquer ce rappel',
                    icon: const Icon(Icons.close),
                    onPressed: () => ref
                        .read(sauvegardeProtegeeProvider.notifier)
                        .masquerRappel(),
                  ),
                  onTap: () => _sauvegarder(context, ref),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
            ],
            Card(
              child: Column(
                children: [
                  ListTile(
                    key: const Key('compte_sauvegarde_auto'),
                    leading: const Icon(Icons.shield_outlined),
                    title: const Text('Sauvegarde automatique locale'),
                    subtitle: Text(
                      sauvegardeProtegee.aSauvegardeAuto
                          ? 'Dernière copie '
                                '${libelleDateSauvegarde(sauvegardeProtegee.dateAuto, maintenant)} '
                                'sur cet appareil, régénérée chaque jour.'
                          : 'Une copie datée de vos données sera conservée '
                                'sur cet appareil dès demain, puis chaque jour.',
                    ),
                    trailing: sauvegardeProtegee.aSauvegardeAuto
                        ? TextButton(
                            key: const Key('compte_restaurer_auto'),
                            onPressed: () => _restaurerAuto(context, ref),
                            child: const Text('Restaurer'),
                          )
                        : null,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_export_sauvegarde'),
                    leading: const Icon(Icons.ios_share_outlined),
                    title: const Text('Exporter ma sauvegarde'),
                    subtitle: Text(
                      sauvegardeProtegee.dateExportManuel == null
                          ? 'Jamais exportée : gardez une copie hors de '
                                'l’appareil'
                          : 'Dernier export '
                                '${libelleDateSauvegarde(sauvegardeProtegee.dateExportManuel, maintenant)}',
                    ),
                    onTap: () => _sauvegarder(context, ref),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_sauvegarde'),
                    leading: const Icon(Icons.backup_outlined),
                    title: const Text('Sauvegarder (JSON)'),
                    subtitle: const Text(
                      'Articles, ventes, frais et préférences dans un '
                      'fichier à vous',
                    ),
                    onTap: () => _sauvegarder(context, ref),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_restauration'),
                    leading: const Icon(Icons.settings_backup_restore),
                    title: const Text('Restaurer une sauvegarde'),
                    subtitle: const Text(
                      'Coller le JSON : confirmation demandée avant '
                      'tout remplacement',
                    ),
                    onTap: () => _restaurer(context, ref),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_export_csv'),
                    leading: const Icon(Icons.download_outlined),
                    title: const Text('Exporter les ventes (CSV)'),
                    subtitle: const Text('Toutes les ventes, marges réelles'),
                    onTap: () => _exporterCsv(context, ref),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_export_stock'),
                    leading: const Icon(Icons.inventory_outlined),
                    title: const Text('Exporter le stock complet (CSV)'),
                    subtitle: const Text(
                      'Articles actifs et vendus, réimportable par '
                      'l’import d’articles',
                    ),
                    onTap: () => _exporterStockCsv(context, ref),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('compte_effacer'),
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      'Effacer toutes mes données',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: theme.colorScheme.error,
                      ),
                    ),
                    subtitle: const Text(
                      'Articles, ventes et profil local, définitivement',
                    ),
                    onTap: () => _effacer(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Card(
              child: ListTile(
                key: const Key('compte_aide'),
                leading: const Icon(Icons.help_outline),
                title: const Text('Aide'),
                subtitle: const Text('Questions fréquentes et contact support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/aide'),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Confidentialité', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vos données restent sur cet appareil : pas de '
                      'serveur, pas de compte en ligne, pas de mot de '
                      'passe à retenir ou à perdre. La sauvegarde JSON '
                      'ci-dessus est votre filet de sécurité si vous '
                      'changez de téléphone.',
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => context.go('/confidentialite'),
                          child: const Text('Confidentialité'),
                        ),
                        TextButton(
                          onPressed: () => context.go('/cgu'),
                          child: const Text('Conditions d’utilisation'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Center(
              child: Text(
                'StockFripe version $versionApplication',
                key: const Key('compte_version'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Crée (boutique null) ou modifie un profil boutique : nom,
  /// ville optionnelle et couleur de badge.
  /// Objectif mensuel d'une boutique (V17) : montant en €, vide
  /// ou 0 = retirer l'objectif.
  Future<void> _modifierObjectifBoutique(
    BuildContext context,
    WidgetRef ref,
    StatsBoutique stat,
  ) async {
    final actuel = ref.read(objectifsBoutiqueProvider)[stat.boutiqueId];
    final controleur = TextEditingController(
      text: actuel == null
          ? ''
          : actuel.toStringAsFixed(2).replaceAll('.', ','),
    );
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Objectif mensuel — ${stat.nom}'),
        content: TextField(
          key: const Key('champ_objectif_boutique'),
          controller: controleur,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Bénéfice visé par mois',
            suffixText: '€',
            helperText: 'Vide ou 0 : aucun objectif pour cette boutique.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('confirmer_objectif_boutique'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if ((confirme ?? false) && stat.boutiqueId != null) {
      await ref
          .read(objectifsBoutiqueProvider.notifier)
          .definir(stat.boutiqueId!, parseMontant(controleur.text) ?? 0);
    }
  }

  Future<void> _modifierBoutique(
    BuildContext context,
    WidgetRef ref,
    ProfilBoutique? boutique,
  ) async {
    final controleurNom = TextEditingController(text: boutique?.nom ?? '');
    final controleurVille = TextEditingController(text: boutique?.ville ?? '');
    var couleur = boutique?.couleur ?? couleursBadgeBoutique.first;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            boutique == null ? 'Nouvelle boutique' : 'Modifier la boutique',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('boutique_champ_nom'),
                  controller: controleurNom,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la boutique',
                    hintText: 'Ex. Fripe de Léa',
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppTokens.espaceM),
                TextField(
                  key: const Key('boutique_champ_ville'),
                  controller: controleurVille,
                  decoration: const InputDecoration(
                    labelText: 'Ville (optionnel)',
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppTokens.espaceM),
                const Text('Couleur du badge'),
                const SizedBox(height: AppTokens.espaceS),
                Wrap(
                  spacing: AppTokens.espaceS,
                  children: [
                    for (final c in couleursBadgeBoutique)
                      ChoiceChip(
                        key: Key('boutique_couleur_$c'),
                        label: const Text(' '),
                        selected: couleur == c,
                        selectedColor: Color(c),
                        backgroundColor: Color(c).withValues(alpha: 0.45),
                        onSelected: (_) => setState(() => couleur = c),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              key: const Key('boutique_enregistrer'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (!(confirme ?? false)) return;
    final notifier = ref.read(boutiquesProvider.notifier);
    if (boutique == null) {
      if (controleurNom.text.trim().isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donnez un nom à la nouvelle boutique.'),
            ),
          );
        }
        return;
      }
      await notifier.ajouter(
        nom: controleurNom.text,
        ville: controleurVille.text,
        couleur: couleur,
      );
    } else {
      await notifier.modifier(
        boutique.id,
        nom: controleurNom.text,
        ville: controleurVille.text,
        couleur: couleur,
      );
    }
  }

  Future<void> _supprimerBoutique(
    BuildContext context,
    WidgetRef ref,
    ProfilBoutique boutique,
  ) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette boutique ?'),
        content: Text(
          '« ${boutique.nomAffiche} » sera supprimée. Vos articles '
          'et ventes ne sont pas rattachés aux boutiques : rien '
          'd’autre ne change.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('boutique_supprimer_confirmer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(boutiquesProvider.notifier).supprimer(boutique.id);
    }
  }

  Future<void> _exporterStockCsv(BuildContext context, WidgetRef ref) async {
    final articles = ref.read(tousArticlesProvider).value ?? const [];
    final ventes = ref.read(ventesProvider).value ?? const [];
    await _partagerTexte(
      context,
      contenu: genererCsvStock(articles, [for (final v in ventes) v.vente]),
      nomFichier: 'stock_stockfripe.csv',
      sujet: 'Export du stock StockFripe',
      titreRepli: 'Export CSV du stock',
    );
  }

  Future<void> _modifierNom(
    BuildContext context,
    WidgetRef ref,
    String actuel,
  ) async {
    final controleur = TextEditingController(text: actuel);
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nom de la boutique'),
        content: TextField(
          key: const Key('compte_champ_nom'),
          controller: controleur,
          decoration: const InputDecoration(
            labelText: 'Nom de boutique ou pseudo',
            hintText: 'Ex. Fripe de Léa',
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('compte_enregistrer_nom'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(nomBoutiqueProvider.notifier).choisir(controleur.text);
    }
  }

  Future<void> _partagerTexte(
    BuildContext context, {
    required String contenu,
    required String nomFichier,
    required String sujet,
    required String titreRepli,
  }) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(contenu),
              name: nomFichier,
              mimeType: nomFichier.endsWith('.json')
                  ? 'application/json'
                  : 'text/csv',
            ),
          ],
          subject: sujet,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(titreRepli),
            content: SingleChildScrollView(child: SelectableText(contenu)),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: contenu));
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

  Future<void> _sauvegarder(BuildContext context, WidgetRef ref) async {
    final json = await construireSauvegarde(ref);
    await ref
        .read(sauvegardeProtegeeProvider.notifier)
        .enregistrerExportManuel();
    if (!context.mounted) return;
    await _partagerTexte(
      context,
      contenu: json,
      nomFichier: 'sauvegarde_stockfripe.json',
      sujet: 'Sauvegarde StockFripe',
      titreRepli: 'Sauvegarde JSON',
    );
  }

  /// Restaure la sauvegarde automatique locale en 1 tap, après
  /// confirmation (même validation stricte que la restauration
  /// manuelle V3).
  Future<void> _restaurerAuto(BuildContext context, WidgetRef ref) async {
    final json = ref
        .read(sauvegardeProtegeeProvider.notifier)
        .lireSauvegardeAuto();
    if (json == null) return;
    Sauvegarde sauvegarde;
    try {
      sauvegarde = decoderSauvegarde(json);
    } on FormatException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sauvegarde automatique illisible : ${e.message}'),
          ),
        );
      }
      return;
    }
    if (!context.mounted) return;
    await _confirmerEtRestaurer(context, ref, sauvegarde);
  }

  Future<void> _exporterCsv(BuildContext context, WidgetRef ref) async {
    final ventes = ref.read(ventesProvider).value ?? const [];
    await _partagerTexte(
      context,
      contenu: genererCsvVentes(ventes),
      nomFichier: 'ventes_stockfripe.csv',
      sujet: 'Export des ventes StockFripe',
      titreRepli: 'Export CSV',
    );
  }

  Future<void> _restaurer(BuildContext context, WidgetRef ref) async {
    final controleur = TextEditingController();
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurer une sauvegarde'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Collez le contenu de votre sauvegarde JSON. Elle sera '
                'vérifiée avant tout remplacement.',
              ),
              const SizedBox(height: AppTokens.espaceM),
              TextField(
                key: const Key('compte_restauration_texte'),
                controller: controleur,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Collez votre sauvegarde JSON ici',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('compte_restauration_verifier'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Vérifier'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !context.mounted) return;

    Sauvegarde sauvegarde;
    try {
      sauvegarde = decoderSauvegarde(controleur.text);
    } on FormatException catch (e) {
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Sauvegarde invalide'),
            content: Text(e.message),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ],
          ),
        );
      }
      return;
    }
    if (!context.mounted) return;
    await _confirmerEtRestaurer(context, ref, sauvegarde);
  }

  /// Confirmation explicite puis remplacement tout-ou-rien.
  Future<void> _confirmerEtRestaurer(
    BuildContext context,
    WidgetRef ref,
    Sauvegarde sauvegarde,
  ) async {
    final remplace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remplacer vos données ?'),
        content: Text(
          'Sauvegarde du '
          '${DateFormat('d MMMM yyyy', 'fr_FR').format(sauvegarde.exporteLe)} : '
          '${sauvegarde.resume}.\n\n'
          'Vos données actuelles seront remplacées par celles de la '
          'sauvegarde. Pensez à sauvegarder l’état actuel avant si '
          'vous hésitez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('compte_restauration_confirmer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remplacer'),
          ),
        ],
      ),
    );
    if (!(remplace ?? false) || !context.mounted) return;

    final resume = await restaurerSauvegarde(ref, sauvegarde);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sauvegarde restaurée : $resume.')),
      );
    }
  }

  Future<void> _effacer(BuildContext context, WidgetRef ref) async {
    final premier = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer toutes vos données ?'),
        content: const Text(
          'Articles, ventes, profils de frais et nom de boutique '
          'seront supprimés de cet appareil. Cette action est '
          'définitive : pensez à faire une sauvegarde JSON avant.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('compte_effacer_premier'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
    if (!(premier ?? false) || !context.mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vraiment tout effacer ?'),
        content: const Text(
          'Dernière confirmation : il n’y aura aucun moyen de '
          'récupérer ces données sans sauvegarde.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non, garder mes données'),
          ),
          FilledButton(
            key: const Key('compte_effacer_confirmer'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui, tout effacer'),
          ),
        ],
      ),
    );
    if (!(second ?? false) || !context.mounted) return;

    await effacerToutesDonnees(ref);
    ref.invalidate(sauvegardeProtegeeProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toutes vos données ont été effacées.')),
      );
    }
  }
}

/// Ligne objectif mensuel d'une boutique (V17) : jauge de
/// progression du bénéfice du mois, ou invitation à définir un
/// objectif. Le crayon rouvre le dialogue d'édition.
class _ObjectifBoutiqueLigne extends StatelessWidget {
  const _ObjectifBoutiqueLigne({
    required this.stat,
    required this.progression,
    required this.onModifier,
  });

  final StatsBoutique stat;
  final ProgressionObjectifBoutique? progression;
  final VoidCallback onModifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progression = this.progression;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.espaceM,
        0,
        AppTokens.espaceS,
        AppTokens.espaceS,
      ),
      child: Row(
        children: [
          Expanded(
            child: progression == null
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: Key('objectif_boutique_modifier_${stat.boutiqueId}'),
                      onPressed: onModifier,
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: const Text('Définir un objectif mensuel'),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Objectif du mois : '
                        '${_formatEuros.format(progression.realise)} / '
                        '${_formatEuros.format(progression.objectif)} '
                        '(${progression.pourcentage} %'
                        '${progression.atteint ? ', atteint' : ''})',
                        key: Key('objectif_boutique_${stat.boutiqueId}'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppTokens.espaceXs),
                      LinearProgressIndicator(
                        key: Key('objectif_boutique_jauge_${stat.boutiqueId}'),
                        value: progression.ratio,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(AppTokens.rayonS),
                      ),
                    ],
                  ),
          ),
          if (progression != null)
            IconButton(
              key: Key('objectif_boutique_modifier_${stat.boutiqueId}'),
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: 'Modifier l’objectif mensuel',
              onPressed: onModifier,
            ),
        ],
      ),
    );
  }
}
