import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../calcul/application/profils_frais_provider.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../application/plateformes_provider.dart';
import '../domain/plateforme.dart';
import 'badge_plateforme.dart';

final _formatPourcent = NumberFormat('0.0', 'fr_FR');
final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Gestion des plateformes (étape 13, V4) : catalogue pré-inséré,
/// activation, frais, ajout personnalisé avec choix du badge
/// (couleur, icône, initiales).
class PlateformesPage extends ConsumerWidget {
  const PlateformesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plateformes = ref.watch(plateformesProvider);
    final profils = ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    ProfilFrais profilDe(String nom) => profils.firstWhere(
      (p) => p.plateforme == nom,
      orElse: () => ProfilFrais(plateforme: nom, pourcentage: 0, fixe: 0),
    );

    return Scaffold(
      appBar: AppBar(title: const TitreMarque('Mes plateformes')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('plateforme_ajouter'),
        onPressed: () => _formulaire(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            const Text(
              'Activez les plateformes que vous utilisez, réglez leurs '
              'frais et ajoutez les vôtres avec votre badge. Badges '
              'originaux : StockFripe est indépendante et non affiliée '
              'aux plateformes citées.',
            ),
            const SizedBox(height: AppTokens.espaceM),
            Card(
              child: Column(
                children: [
                  for (final p in plateformes)
                    ListTile(
                      key: Key('plateforme_${p.nom}'),
                      leading: BadgePlateforme(info: p),
                      title: Text(p.nom),
                      subtitle: Text(
                        '${_formatPourcent.format(profilDe(p.nom).pourcentage * 100)} % '
                        '+ ${_formatEuros.format(profilDe(p.nom).fixe)}'
                        '${p.personnalisee ? ' · personnalisée' : ''}'
                        '${p.active ? '' : ' · désactivée'}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: Key('plateforme_frais_${p.nom}'),
                            tooltip: 'Frais de ${p.nom}',
                            icon: const Icon(Icons.percent_outlined),
                            onPressed: () =>
                                _editerFrais(context, ref, profilDe(p.nom)),
                          ),
                          Switch(
                            key: Key('plateforme_active_${p.nom}'),
                            value: p.active,
                            onChanged: (_) async {
                              final ok = await ref
                                  .read(plateformesProvider.notifier)
                                  .basculerActive(p.nom);
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Gardez au moins une plateforme '
                                      'active.',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      onTap: p.personnalisee
                          ? () => _formulaire(context, ref, existante: p)
                          : null,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceXxl),
          ],
        ),
      ),
    );
  }

  Future<void> _editerFrais(
    BuildContext context,
    WidgetRef ref,
    ProfilFrais profil,
  ) async {
    final taux = TextEditingController(
      text: profil.pourcentage == 0
          ? ''
          : (profil.pourcentage * 100).toStringAsFixed(1).replaceAll('.', ','),
    );
    final fixe = TextEditingController(
      text: profil.fixe == 0
          ? ''
          : profil.fixe.toStringAsFixed(2).replaceAll('.', ','),
    );
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Frais « ${profil.plateforme} »'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('plateforme_frais_taux'),
              controller: taux,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Pourcentage prélevé',
                suffixText: '%',
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            TextField(
              key: const Key('plateforme_frais_fixe'),
              controller: fixe,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Frais fixe par vente',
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
            key: const Key('plateforme_frais_enregistrer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await majProfilFrais(
        ref,
        ProfilFrais(
          plateforme: profil.plateforme,
          pourcentage: (parseMontant(taux.text) ?? 0) / 100,
          fixe: parseMontant(fixe.text) ?? 0,
        ),
      );
    }
  }

  Future<void> _formulaire(
    BuildContext context,
    WidgetRef ref, {
    PlateformeInfo? existante,
  }) async {
    final nom = TextEditingController(text: existante?.nom ?? '');
    final initiales = TextEditingController(text: existante?.initiales ?? '');
    final taux = TextEditingController();
    final fixe = TextEditingController();
    var couleur = existante?.couleur ?? palettePlateformes.first;
    var icone = existante?.icone ?? 'storefront';
    String? erreur;

    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final apercu = PlateformeInfo(
            nom: nom.text.trim().isEmpty ? 'Ma plateforme' : nom.text.trim(),
            couleur: couleur,
            initiales: initiales.text.trim().isEmpty
                ? initialesDepuisNom(
                    nom.text.trim().isEmpty ? 'Ma plateforme' : nom.text,
                  )
                : initiales.text.trim(),
            icone: icone,
            personnalisee: true,
          );
          return AlertDialog(
            title: Text(
              existante == null
                  ? 'Nouvelle plateforme'
                  : 'Modifier la plateforme',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: BadgePlateforme(info: apercu, taille: 72)),
                  const SizedBox(height: AppTokens.espaceM),
                  TextField(
                    key: const Key('plateforme_nom'),
                    controller: nom,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nom de la plateforme',
                      errorText: erreur,
                    ),
                    onChanged: (_) => setState(() => erreur = null),
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  TextField(
                    key: const Key('plateforme_initiales'),
                    controller: initiales,
                    maxLength: 3,
                    decoration: const InputDecoration(
                      labelText: 'Initiales du badge (optionnel)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  const Text('Couleur du badge'),
                  const SizedBox(height: AppTokens.espaceS),
                  Wrap(
                    spacing: AppTokens.espaceS,
                    runSpacing: AppTokens.espaceS,
                    children: [
                      for (final c in palettePlateformes)
                        InkWell(
                          key: Key('plateforme_couleur_$c'),
                          onTap: () => setState(() => couleur = c),
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Color(c),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: couleur == c
                                    ? AppTokens.limeAccent
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: couleur == c
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 20,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                  const Text('Icône du badge'),
                  const SizedBox(height: AppTokens.espaceS),
                  Wrap(
                    spacing: AppTokens.espaceS,
                    runSpacing: AppTokens.espaceS,
                    children: [
                      for (final cle in iconesPlateformes)
                        ChoiceChip(
                          key: Key('plateforme_icone_$cle'),
                          avatar: Icon(iconePlateforme(cle), size: 18),
                          label: const SizedBox.shrink(),
                          selected: icone == cle,
                          onSelected: (_) => setState(() => icone = cle),
                        ),
                    ],
                  ),
                  if (existante == null) ...[
                    const SizedBox(height: AppTokens.espaceM),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('plateforme_nouveau_taux'),
                            controller: taux,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Frais %',
                              suffixText: '%',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.espaceM),
                        Expanded(
                          child: TextField(
                            key: const Key('plateforme_nouveau_fixe'),
                            controller: fixe,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Frais fixe',
                              suffixText: '€',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              if (existante != null)
                TextButton(
                  key: const Key('plateforme_supprimer'),
                  onPressed: () async {
                    await ref
                        .read(plateformesProvider.notifier)
                        .supprimer(existante.nom);
                    if (context.mounted) Navigator.pop(context, false);
                  },
                  child: const Text('Supprimer'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                key: const Key('plateforme_enregistrer'),
                onPressed: () {
                  final validation = validerNomPlateforme(
                    ref.read(plateformesProvider),
                    nom.text,
                    nomActuel: existante?.nom,
                  );
                  if (validation != null) {
                    setState(() => erreur = validation);
                    return;
                  }
                  Navigator.pop(context, true);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );

    if (!(confirme ?? false)) return;
    final info = PlateformeInfo(
      nom: nom.text.trim(),
      couleur: couleur,
      initiales: initiales.text.trim().isEmpty
          ? initialesDepuisNom(nom.text)
          : initiales.text.trim(),
      icone: icone,
      personnalisee: true,
      active: existante?.active ?? true,
    );
    final notifier = ref.read(plateformesProvider.notifier);
    if (existante == null) {
      await notifier.ajouter(info);
      await majProfilFrais(
        ref,
        ProfilFrais(
          plateforme: info.nom,
          pourcentage: (parseMontant(taux.text) ?? 0) / 100,
          fixe: parseMontant(fixe.text) ?? 0,
        ),
      );
    } else {
      await notifier.modifier(existante.nom, info);
    }
  }
}
