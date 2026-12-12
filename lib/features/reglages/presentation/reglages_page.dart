import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
import '../../abonnement/application/abonnement_providers.dart';
import '../../abonnement/domain/abonnement.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../stock/application/stock_providers.dart';
import '../application/theme_prefs_provider.dart';
import '../domain/export_csv.dart';

final _formatPourcent = NumberFormat('0.0', 'fr_FR');
final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Réglages » : frais par plateforme, export CSV, thème,
/// informations légales. (L'abonnement arrive à l'étape 6.)
class ReglagesPage extends ConsumerWidget {
  const ReglagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profils =
        ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final modeTheme = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Text(
              'Frais par plateforme',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  for (final p in profils)
                    ListTile(
                      key: Key('profil_${p.plateforme}'),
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
            Text('Export', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: ListTile(
                key: const Key('export_csv'),
                leading: const Icon(Icons.download_outlined),
                title: const Text('Exporter les ventes (CSV)'),
                subtitle: const Text('Toutes les ventes, avec marges réelles'),
                onTap: () => _exporterCsv(context, ref),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Thème', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: SegmentedButton<ThemeMode>(
                  key: const Key('choix_theme'),
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Système'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Clair'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Sombre'),
                    ),
                  ],
                  selected: {modeTheme},
                  onSelectionChanged: (choix) => ref
                      .read(themeModeProvider.notifier)
                      .choisir(choix.first),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text(
              'Abonnement',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: ListTile(
                key: const Key('tuile_abonnement'),
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(
                  ref.watch(premiumProvider).value ?? false
                      ? 'Premium actif'
                      : 'Version gratuite',
                ),
                subtitle: Text(
                  ref.watch(premiumProvider).value ?? false
                      ? 'Articles illimités'
                      : '$plafondArticlesGratuits articles actifs maximum',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/abonnement'),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('À propos', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'StockFripe — calculateur de marge et suivi de stock '
                      'pour revendeurs d’occasion. Application '
                      'indépendante, non affiliée à Vinted, Leboncoin, '
                      'Vestiaire Collective, eBay ou toute autre plateforme '
                      'citée. Les données restent sur votre appareil.',
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    Wrap(
                      children: [
                        TextButton(
                          key: const Key('a_propos_confidentialite'),
                          onPressed: () =>
                              launchUrl(Uri.parse(urlConfidentialite)),
                          child: const Text('Confidentialité'),
                        ),
                        TextButton(
                          key: const Key('a_propos_cgu'),
                          onPressed: () => launchUrl(Uri.parse(urlCgu)),
                          child: const Text('Conditions d’utilisation'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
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
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Frais en % du prix de vente',
                suffixText: '%',
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            TextField(
              key: const Key('profil_fixe'),
              controller: fixe,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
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
              name: 'ventes_stockfripe.csv',
              mimeType: 'text/csv',
            ),
          ],
          subject: 'Export des ventes StockFripe',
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
}
