import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../../accomplissements/application/accomplissements_providers.dart';
import '../../abonnement/domain/abonnement.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../calcul/domain/prix_plancher.dart';
import '../../compte/application/compte_providers.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../notifications/application/notifications_provider.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../stock/application/stock_providers.dart';
import '../../../core/theme/couleur_accent.dart';
import '../application/couleur_accent_provider.dart';
import '../application/taille_texte_provider.dart';
import '../domain/taille_texte.dart';
import '../application/preferences_pro_provider.dart';
import '../application/theme_prefs_provider.dart';
import '../domain/export_csv.dart';
import '../domain/import_csv.dart';

final _formatPourcent = NumberFormat('0.0', 'fr_FR');
final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Réglages » : un hub organisé en groupes. Chaque groupe mène à
/// une page dédiée (frais, cotisations, données, apparence…) au lieu d'une
/// longue liste de vingt réglages mélangés.
class ReglagesPage extends ConsumerWidget {
  const ReglagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nom = ref.watch(nomBoutiqueProvider).trim();
    final premium = ref.watch(premiumProvider).value ?? false;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Réglages')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.espaceM,
            AppTokens.espaceS,
            AppTokens.espaceM,
            AppTokens.espaceL,
          ),
          children: [
            // --- Profil -------------------------------------------------
            CarteHero(
              premium: premium,
              padding: EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('tuile_compte'),
                  onTap: () => context.go('/compte'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.espaceL),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppTokens.limeAccent,
                          child: Text(
                            initialesBoutique(nom),
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 20,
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
                                nom.isEmpty ? 'Ma boutique' : nom,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppTokens.creme,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Profil, boutiques et sauvegardes',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTokens.creme.withValues(
                                    alpha: 0.88,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppTokens.espaceS),
                              _PastillePlan(premium: premium),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppTokens.creme),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),

            // --- Abonnement ---------------------------------------------
            _Groupe(
              tuiles: [
                ListTile(
                  key: const Key('tuile_abonnement'),
                  leading: const _PuceReglage(Icons.workspace_premium_outlined),
                  title: Text(premium ? 'Premium actif' : 'Version gratuite'),
                  subtitle: Text(
                    premium
                        ? 'Articles illimités'
                        : '$plafondArticlesGratuits articles actifs maximum',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/abonnement'),
                ),
                ListTile(
                  key: const Key('tuile_gerer_abonnement'),
                  leading: const _PuceReglage(Icons.manage_accounts_outlined),
                  title: const Text('Gérer mon abonnement'),
                  subtitle: const Text(
                    'Plan, usage, restauration, annulation via le store',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/abonnement/gerer'),
                ),
              ],
            ),

            // --- Ma boutique --------------------------------------------
            const TitreSection(titre: 'Personnalisation'),
            _Groupe(
              tuiles: [
                const _Tuile(
                  key: Key('tuile_apparence'),
                  icone: Icons.palette_outlined,
                  titre: 'Apparence',
                  sousTitre:
                      'Thème clair ou sombre, couleur d’accent, '
                      'taille du texte',
                  route: '/reglages/apparence',
                ),
                _Tuile(
                  key: const Key('tuile_notifications'),
                  leading: _PuceReglage(
                    Icons.notifications_outlined,
                    badge: ref.watch(notificationsNonLuesProvider),
                  ),
                  titre: 'Notifications',
                  sousTitre:
                      'Stock dormant, objectif, DAC7, bilan hebdomadaire',
                  route: '/notifications',
                ),
              ],
            ),
            const TitreSection(titre: 'Ma boutique'),
            const _Groupe(
              tuiles: [
                _Tuile(
                  key: Key('tuile_plateformes'),
                  icone: Icons.storefront_outlined,
                  titre: 'Mes plateformes',
                  sousTitre: 'Badges, activation et plateformes personnalisées',
                  route: '/plateformes',
                ),
                _Tuile(
                  key: Key('tuile_frais'),
                  icone: Icons.percent_outlined,
                  titre: 'Frais par plateforme',
                  sousTitre: 'Les taux utilisés dans tous vos calculs de marge',
                  route: '/reglages/frais',
                ),
                _Tuile(
                  key: Key('tuile_fiscal'),
                  icone: Icons.account_balance_outlined,
                  titre: 'Cotisations et objectifs',
                  sousTitre: 'Statut fiscal, objectif mensuel et annuel',
                  route: '/reglages/fiscal',
                ),
                _Tuile(
                  key: Key('tuile_depenses'),
                  icone: Icons.receipt_long_outlined,
                  titre: 'Dépenses',
                  sousTitre:
                      'Emballage, déplacements, stand : le bénéfice net réel',
                  route: '/depenses',
                ),
                _Tuile(
                  key: Key('tuile_contacts'),
                  icone: Icons.contacts_outlined,
                  titre: 'Contacts',
                  sousTitre:
                      'Acheteurs et fournisseurs, statistiques par contact',
                  route: '/contacts',
                ),
                _Tuile(
                  key: Key('tuile_soldes'),
                  icone: Icons.local_offer_outlined,
                  titre: 'Soldes',
                  sousTitre: 'Campagnes de remise sur une sélection d’articles',
                  route: '/soldes',
                ),
                _Tuile(
                  key: Key('tuile_etiquettes'),
                  icone: Icons.qr_code_2_outlined,
                  titre: 'Étiquettes inventaire',
                  sousTitre: 'Codes SF-0001 de vos articles, prêts à imprimer',
                  route: '/etiquettes',
                ),
              ],
            ),
            const TitreSection(titre: 'Données et administration'),
            const _Groupe(
              tuiles: [
                _Tuile(
                  key: Key('tuile_donnees'),
                  icone: Icons.storage_outlined,
                  titre: 'Exports, imports et sauvegardes',
                  sousTitre: 'CSV, livre des recettes, sauvegarde, effacement',
                  route: '/reglages/donnees',
                ),
                _Tuile(
                  key: Key('tuile_activite'),
                  icone: Icons.history_outlined,
                  titre: 'Journal d’activité',
                  sousTitre: 'Ajouts, ventes, reposts et lots, jour par jour',
                  route: '/activite',
                ),
              ],
            ),
            const TitreSection(titre: 'Aide et informations'),
            _Groupe(
              tuiles: [
                _Tuile(
                  key: const Key('tuile_nouveautes'),
                  leading: _PuceReglage(
                    Icons.new_releases_outlined,
                    pastille: ref.watch(badgeNouveautesProvider),
                    clePastille: const Key('tuile_nouveautes_badge'),
                  ),
                  titre: 'Nouveautés',
                  sousTitre: 'Ce qui a changé, de la 2.0 à la 3.0',
                  route: '/nouveautes',
                ),
                const _Tuile(
                  key: Key('tuile_presentation'),
                  icone: Icons.slideshow_outlined,
                  titre: 'Revoir la présentation',
                  sousTitre: 'Les 3 écrans de bienvenue de Margeo',
                  route: '/presentation',
                ),
                const _Tuile(
                  key: Key('tuile_aide'),
                  icone: Icons.help_outline,
                  titre: 'Aide',
                  sousTitre: 'Questions fréquentes, support, pages légales',
                  route: '/aide',
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.espaceS,
              ),
              child: Text(
                'Margeo — calculateur de marge et suivi de stock pour '
                'revendeurs d’occasion. Application indépendante, non '
                'affiliée à Vinted, Leboncoin, Vestiaire Collective, eBay ou '
                'toute autre plateforme citée. Les données restent sur votre '
                'appareil.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                ),
              ),
            ),
            Wrap(
              children: [
                TextButton(
                  key: const Key('a_propos_confidentialite'),
                  onPressed: () => context.go('/confidentialite'),
                  child: const Text('Confidentialité'),
                ),
                TextButton(
                  key: const Key('a_propos_cgu'),
                  onPressed: () => context.go('/cgu'),
                  child: const Text('Conditions d’utilisation'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Plan actuel (pastille sur la carte profil).
class _PastillePlan extends StatelessWidget {
  const _PastillePlan({required this.premium});

  final bool premium;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTokens.foretProfond.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: (premium ? AppTokens.dorePremium : AppTokens.cyanElectrique)
              .withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            premium ? Icons.workspace_premium : Icons.bolt_outlined,
            size: 14,
            color: premium ? AppTokens.dorePremium : AppTokens.limeAccent,
          ),
          const SizedBox(width: 4),
          Text(
            premium ? 'Premium' : 'Plan gratuit',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: premium ? AppTokens.dorePremium : AppTokens.limeAccent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icône de réglage dans une pastille arrondie teintée, avec compteur ou
/// point de notification optionnels.
class _PuceReglage extends StatelessWidget {
  const _PuceReglage(
    this.icone, {
    this.badge = 0,
    this.pastille = false,
    this.clePastille,
  });

  final IconData icone;
  final int badge;
  final bool pastille;
  final Key? clePastille;

  @override
  Widget build(BuildContext context) {
    final primaire = Theme.of(context).colorScheme.primary;
    Widget icone = Icon(this.icone, size: 22, color: primaire);
    if (badge > 0 || pastille) {
      icone = Badge(
        key: clePastille,
        isLabelVisible: badge > 0 || pastille,
        label: badge > 0 ? Text('$badge') : null,
        child: icone,
      );
    }
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: primaire.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: icone),
    );
  }
}

/// Ligne de navigation d'un groupe de réglages.
class _Tuile extends StatelessWidget {
  const _Tuile({
    super.key,
    this.icone,
    this.leading,
    required this.titre,
    required this.sousTitre,
    required this.route,
  });

  final IconData? icone;
  final Widget? leading;
  final String titre;
  final String sousTitre;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading ?? _PuceReglage(icone ?? Icons.circle_outlined),
      title: Text(titre),
      subtitle: Text(sousTitre),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(route),
    );
  }
}

/// Carte regroupant des lignes séparées par un trait fin.
class _Groupe extends StatelessWidget {
  const _Groupe({required this.tuiles});

  final List<Widget> tuiles;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < tuiles.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 68),
            tuiles[i],
          ],
        ],
      ),
    );
  }
}

/// Sections de Réglages affichées sur leur propre page.
enum SectionReglages {
  frais('Frais par plateforme'),
  fiscal('Cotisations et objectifs'),
  donnees('Données et administration'),
  apparence('Apparence');

  const SectionReglages(this.titre);

  final String titre;
}

/// Page d'une section de réglages (frais, cotisations et objectifs,
/// données, apparence).
class ReglagesSectionPage extends ConsumerWidget {
  const ReglagesSectionPage({super.key, required this.section});

  final SectionReglages section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profils = ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final modeTheme = ref.watch(themeModeProvider);

    final List<Widget> blocs = switch (section) {
      SectionReglages.frais => [
        Card(
          child: Column(
            children: [
              for (final p in profils)
                ListTile(
                  key: Key('profil_${p.plateforme}'),
                  leading: BadgePlateformeParNom(nom: p.plateforme),
                  title: Text(p.plateforme),
                  subtitle: Text(
                    '${_formatPourcent.format(p.pourcentage * 100)} % '
                    '+ ${_formatEuros.format(p.fixe)}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editerProfil(context, ref, p),
                ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(AppTokens.espaceS),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: AppTokens.ambreAvertissement,
              ),
              SizedBox(width: AppTokens.espaceS),
              Expanded(
                child: Text(
                  'Les frais changent : renseignez les valeurs réelles '
                  'de vos plateformes avant de compter sur les marges.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
      ],
      SectionReglages.fiscal => [
        const _SectionCotisations(),
        const SizedBox(height: AppTokens.espaceM),
        const _SectionObjectif(),
        const SizedBox(height: AppTokens.espaceL),
        const _SectionObjectifAnnuel(),
        const SizedBox(height: AppTokens.espaceM),
      ],
      SectionReglages.donnees => [
        const TitreSection(titre: 'Administration'),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('admin_compte'),
                leading: const _PuceReglage(Icons.shield_outlined),
                title: const Text('Sauvegarde, restauration et effacement'),
                subtitle: const Text(
                  'Sauvegarde automatique, fichier JSON, boutiques, '
                  'suppression de toutes les données',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/compte'),
              ),
              const Divider(height: 1, indent: 68),
              ListTile(
                key: const Key('admin_activite'),
                leading: const _PuceReglage(Icons.history_outlined),
                title: const Text('Journal d’activité'),
                subtitle: const Text('Qui a fait quoi, jour par jour'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/activite'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.espaceS),
        Text('Export', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Column(
            children: [
              ListTile(
                key: const Key('export_csv'),
                leading: const Icon(Icons.download_outlined),
                title: const Text('Exporter les ventes (CSV)'),
                subtitle: const Text('Toutes les ventes, avec marges réelles'),
                onTap: () => _exporterCsv(context, ref),
              ),
              ListTile(
                key: const Key('export_livre_recettes'),
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text('Exporter le livre des recettes (CSV)'),
                subtitle: const Text(
                  'Ventes triées par date : recette, frais, marge',
                ),
                onTap: () => _exporterLivreRecettes(context, ref),
              ),
              ListTile(
                key: const Key('import_csv'),
                leading: const Icon(Icons.upload_outlined),
                title: const Text('Importer des articles (CSV)'),
                subtitle: const Text(
                  'Coller un CSV : les articles sont ajoutés, '
                  'rien n’est écrasé',
                ),
                onTap: () => _importerCsv(context, ref),
              ),
              ListTile(
                key: const Key('import_ventes_csv'),
                leading: const Icon(Icons.point_of_sale_outlined),
                title: const Text('Importer des ventes (CSV)'),
                subtitle: const Text(
                  'Coller un CSV : aperçu, doublons détectés, '
                  'confirmation avant import',
                ),
                onTap: () => context.go('/import-ventes'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
      ],
      SectionReglages.apparence => [
        const _ApercuApparence(),
        const SizedBox(height: AppTokens.espaceM),
        Text('Thème', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: SegmentedButton<ThemeMode>(
              key: const Key('choix_theme'),
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Système')),
                ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
              ],
              selected: {modeTheme},
              onSelectionChanged: (choix) =>
                  ref.read(themeModeProvider.notifier).choisir(choix.first),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
        Text('Couleur d’accent', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        const _SectionCouleurAccent(),
        const SizedBox(height: AppTokens.espaceM),
        Text('Taille du texte', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        const _SectionTailleTexte(),
        const SizedBox(height: AppTokens.espaceM),
      ],
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: TitreMarque(section.titre),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: blocs,
        ),
      ),
    );
  }

  Future<void> _editerProfil(
    BuildContext context,
    WidgetRef ref,
    ProfilFrais profil,
  ) async {
    final taux = TextEditingController(
      text: profil.pourcentage == 0
          ? ''
          : _formatPourcent.format(profil.pourcentage * 100),
    );
    final fixe = TextEditingController(
      text: profil.fixe == 0 ? '' : _formatPourcent.format(profil.fixe),
    );
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Frais « ${profil.plateforme} »'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('profil_taux'),
              controller: taux,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Frais en % du prix de vente',
                suffixText: '%',
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            TextField(
              key: const Key('profil_fixe'),
              controller: fixe,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Frais fixes',
                suffixText: '€',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('profil_enregistrer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await majProfilFrais(
        ref,
        profil.copyWith(
          pourcentage: (parseMontant(taux.text) ?? 0) / 100,
          fixe: parseMontant(fixe.text) ?? 0,
        ),
      );
    }
  }

  Future<void> _exporterCsv(BuildContext context, WidgetRef ref) async {
    final ventes = ref.read(ventesProvider).value ?? [];
    final csv = genererCsvVentes(ventes);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(csv),
              name: 'ventes_margeo.csv',
              mimeType: 'text/csv',
            ),
          ],
          subject: 'Export des ventes Margeo',
        ),
      );
    } catch (_) {
      // Repli : afficher le CSV pour copie manuelle.
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Export CSV'),
            content: SingleChildScrollView(child: SelectableText(csv)),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: csv));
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

  Future<void> _exporterLivreRecettes(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ventes = ref.read(ventesProvider).value ?? [];
    final depenses = ref.read(depensesProvider).value ?? [];
    await _partagerCsv(
      context,
      genererCsvLivreRecettes(ventes, depenses: depenses),
      'livre_recettes_stockfripe.csv',
      'Livre des recettes Margeo',
    );
  }

  Future<void> _partagerCsv(
    BuildContext context,
    String csv,
    String nomFichier,
    String sujet,
  ) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(csv),
              name: nomFichier,
              mimeType: 'text/csv',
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
            title: const Text('Export CSV'),
            content: SingleChildScrollView(child: SelectableText(csv)),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: csv));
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

  Future<void> _importerCsv(BuildContext context, WidgetRef ref) async {
    final controleur = TextEditingController();
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importer des articles (CSV)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Une ligne par article, séparateur « ; » ou « , » :\n'
                'nom;categorie;prix_achat;date_achat;prix_vente_vise;'
                'plateforme;lieu_achat\n'
                'Seuls nom et prix_achat sont obligatoires. Montants au '
                'format 12,50, dates 12/12/2026. En-tête optionnel. '
                'Les articles existants ne sont jamais écrasés.',
              ),
              const SizedBox(height: AppTokens.espaceM),
              TextField(
                key: const Key('import_csv_texte'),
                controller: controleur,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Collez votre CSV ici',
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
            key: const Key('import_csv_confirmer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importer'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !context.mounted) return;

    final resultat = analyserCsvArticles(controleur.text, DateTime.now());
    final premium = ref.read(premiumProvider).value ?? false;
    final actifs = (ref.read(tousArticlesProvider).value ?? const [])
        .where((a) => a.statut != StatutArticle.vendu.code)
        .length;
    var aImporter = resultat.articles;
    var refusesPlafond = 0;
    if (!premium) {
      final places = plafondArticlesGratuits - actifs;
      if (places < aImporter.length) {
        refusesPlafond = aImporter.length - (places < 0 ? 0 : places);
        aImporter = aImporter.take(places < 0 ? 0 : places).toList();
      }
    }
    final base = ref.read(baseDeDonneesProvider);
    for (final a in aImporter) {
      await base.ajouterArticle(
        ArticlesCompanion(
          nom: Value(a.nom),
          categorie: Value(a.categorie),
          dateAchat: Value(a.dateAchat),
          prixAchat: Value(a.prixAchat),
          lieuAchat: Value(a.lieuAchat),
          prixVenteVise: Value(a.prixVenteVise),
          plateforme: Value(a.plateforme),
        ),
      );
    }
    if (!context.mounted) return;
    final rapport = StringBuffer('${aImporter.length} article(s) importé(s).');
    if (refusesPlafond > 0) {
      rapport.write(
        '\n$refusesPlafond article(s) non importé(s) : plafond gratuit '
        'de $plafondArticlesGratuits articles actifs atteint '
        '(Premium lève le plafond).',
      );
    }
    if (resultat.erreurs.isNotEmpty) {
      rapport.write('\n\n${resultat.erreurs.join('\n')}');
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import CSV terminé'),
        content: SingleChildScrollView(
          child: Text(rapport.toString(), key: const Key('import_rapport')),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

/// Réglage des cotisations estimées (étape 10) : statut et taux.
class _SectionCotisations extends ConsumerWidget {
  const _SectionCotisations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reglage = ref.watch(cotisationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cotisations estimées',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownMenu<StatutCotisations>(
                  key: ValueKey('statut_${reglage.statut.name}'),
                  label: const Text('Statut'),
                  initialSelection: reglage.statut,
                  expandedInsets: EdgeInsets.zero,
                  dropdownMenuEntries: [
                    for (final s in StatutCotisations.values)
                      DropdownMenuEntry(value: s, label: s.libelle),
                  ],
                  onSelected: (s) {
                    if (s != null) {
                      ref.read(cotisationsProvider.notifier).choisirStatut(s);
                    }
                  },
                ),
                const SizedBox(height: AppTokens.espaceM),
                _ChampReglage(
                  key: ValueKey('taux_${reglage.statut.name}'),
                  cle: const Key('champ_taux_cotisations'),
                  label: 'Taux de cotisations (% du CA)',
                  suffixe: '%',
                  valeurInitiale: _formatPourcent.format(reglage.taux * 100),
                  onValider: (v) {
                    final taux = parseMontant(v);
                    if (taux != null && taux >= 0) {
                      ref
                          .read(cotisationsProvider.notifier)
                          .choisirTauxPourcent(taux);
                    }
                  },
                ),
                const SizedBox(height: AppTokens.espaceS),
                Text(
                  'Estimation indicative appliquée au prix de vente '
                  '(défaut micro-BIC vente : 12,3 %). Pas un conseil '
                  'fiscal : vérifiez votre situation.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Objectif de bénéfice mensuel (étape 10).
class _SectionObjectif extends ConsumerWidget {
  const _SectionObjectif();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final objectif = ref.watch(objectifMensuelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Objectif mensuel', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: _ChampReglage(
              cle: const Key('champ_objectif_mensuel'),
              label: 'Objectif de bénéfice par mois',
              suffixe: '€',
              valeurInitiale: objectif <= 0
                  ? ''
                  : _formatPourcent.format(objectif),
              onValider: (v) {
                ref
                    .read(objectifMensuelProvider.notifier)
                    .choisir(parseMontant(v) ?? 0);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Objectif de bénéfice annuel (étape 22, V12). 0 = désactivé.
class _SectionObjectifAnnuel extends ConsumerWidget {
  const _SectionObjectifAnnuel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final objectif = ref.watch(objectifAnnuelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Objectif annuel', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ChampReglage(
                  cle: const Key('champ_objectif_annuel'),
                  label: 'Objectif de bénéfice net par an',
                  suffixe: '€',
                  valeurInitiale: objectif <= 0
                      ? ''
                      : _formatPourcent.format(objectif),
                  onValider: (v) {
                    ref
                        .read(objectifAnnuelProvider.notifier)
                        .choisir(parseMontant(v) ?? 0);
                  },
                ),
                const SizedBox(height: AppTokens.espaceS),
                Text(
                  'Jauge de progression au tableau de bord, sur le '
                  'bénéfice net réel de l’année. Vide ou 0 = désactivé.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Champ de réglage validé à la perte de focus / au clavier.
class _ChampReglage extends StatefulWidget {
  const _ChampReglage({
    super.key,
    required this.cle,
    required this.label,
    required this.suffixe,
    required this.valeurInitiale,
    required this.onValider,
  });

  final Key cle;
  final String label;
  final String suffixe;
  final String valeurInitiale;
  final ValueChanged<String> onValider;

  @override
  State<_ChampReglage> createState() => _ChampReglageState();
}

class _ChampReglageState extends State<_ChampReglage> {
  late final TextEditingController _controleur;

  @override
  void initState() {
    super.initState();
    _controleur = TextEditingController(text: widget.valeurInitiale);
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: widget.cle,
      controller: _controleur,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.label,
        suffixText: widget.suffixe,
      ),
      onChanged: widget.onValider,
    );
  }
}

/// Choix de la nuance de bleu (étape 16, V7 ; 8 pastilles depuis
/// la V17) : sélectionnables, aperçu immédiat dans tout le thème.
class _SectionCouleurAccent extends ConsumerWidget {
  const _SectionCouleurAccent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final choisie = ref.watch(couleurAccentProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Wrap(
          spacing: AppTokens.espaceS,
          runSpacing: AppTokens.espaceS,
          children: [
            for (final nuance in NuanceBleue.values)
              SizedBox(
                width: 72,
                child: InkWell(
                  key: Key('choix_accent_${nuance.name}'),
                  borderRadius: BorderRadius.circular(AppTokens.rayonM),
                  onTap: () =>
                      ref.read(couleurAccentProvider.notifier).choisir(nuance),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTokens.espaceS,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: nuance.primaire(sombre),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: nuance == choisie
                                  ? theme.colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: nuance == choisie
                              ? Icon(
                                  Icons.check,
                                  color: sombre
                                      ? AppTokens.encreSurMarqueSombre
                                      : Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(height: AppTokens.espaceXs),
                        Text(
                          nuance.libelle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: nuance == choisie
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Choix de la taille du texte (étape 20, V10) : aperçu immédiat,
/// l'application entière suit le réglage.
class _SectionTailleTexte extends ConsumerWidget {
  const _SectionTailleTexte();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taille = ref.watch(tailleTexteProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                for (final t in TailleTexte.values)
                  ChoiceChip(
                    key: Key('choix_taille_texte_${t.name}'),
                    label: Text(t.libelle),
                    selected: taille == t,
                    onSelected: (_) =>
                        ref.read(tailleTexteProvider.notifier).choisir(t),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            const Text(
              'Aperçu : votre marge nette, en un coup d’œil.',
              key: Key('apercu_taille_texte'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aperçu en direct de l'apparence : une mini-carte et des commandes qui
/// reprennent le thème, la couleur d'accent et la taille de texte choisis.
class _ApercuApparence extends StatelessWidget {
  const _ApercuApparence();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('apercu_apparence'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aperçu', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppTokens.espaceS),
            Row(
              children: [
                const LogoMarque(),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Marge nette', style: theme.textTheme.bodySmall),
                      Text(
                        '+14,00 €',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                FilledButton(onPressed: () {}, child: const Text('Valider')),
                OutlinedButton(onPressed: () {}, child: const Text('Annuler')),
                const Chip(label: Text('Vinted')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
