import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../abonnement/application/gating.dart';
import '../application/profils_frais_provider.dart';
import '../domain/calcul_marge.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatPourcent = NumberFormat('0.0', 'fr_FR');

/// Écran « Calcul rapide » (accueil) : marge nette, marge en % et retour
/// sur investissement calculés en direct pendant la saisie.
class CalculPage extends ConsumerStatefulWidget {
  const CalculPage({super.key});

  @override
  ConsumerState<CalculPage> createState() => _CalculPageState();
}

class _CalculPageState extends ConsumerState<CalculPage> {
  final _prixAchat = TextEditingController();
  final _prixVente = TextEditingController();
  final _fraisEnvoi = TextEditingController();
  final _autresFrais = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final c in [_prixAchat, _prixVente, _fraisEnvoi, _autresFrais]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _prixAchat.dispose();
    _prixVente.dispose();
    _fraisEnvoi.dispose();
    _autresFrais.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profils =
        ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final nomPlateforme = ref.watch(plateformeSelectionneeProvider);
    final profil = profils.firstWhere(
      (p) => p.plateforme == nomPlateforme,
      orElse: () => profils.first,
    );

    final entree = EntreeCalcul(
      prixAchat: parseMontant(_prixAchat.text) ?? 0,
      prixVente: parseMontant(_prixVente.text) ?? 0,
      fraisEnvoi: parseMontant(_fraisEnvoi.text) ?? 0,
      autresFrais: parseMontant(_autresFrais.text) ?? 0,
      profil: profil,
    );
    final resultat = calculerMarge(entree);
    final saisie = _prixVente.text.trim().isNotEmpty ||
        _prixAchat.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Calcul rapide')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            TextField(
              key: const Key('champ_prix_achat'),
              controller: _prixAchat,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix d’achat',
                suffixText: '€',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_prix_vente'),
              controller: _prixVente,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Prix de revente visé',
                suffixText: '€',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('champ_frais_envoi'),
                    controller: _fraisEnvoi,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Frais d’envoi',
                      suffixText: '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: TextField(
                    key: const Key('champ_autres_frais'),
                    controller: _autresFrais,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Autres frais',
                      suffixText: '€',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            DropdownMenu<String>(
              key: const Key('choix_plateforme'),
              label: const Text('Plateforme'),
              initialSelection: profil.plateforme,
              expandedInsets: EdgeInsets.zero,
              dropdownMenuEntries: [
                for (final p in profils)
                  DropdownMenuEntry(value: p.plateforme, label: p.plateforme),
              ],
              onSelected: (valeur) {
                if (valeur != null) {
                  ref
                      .read(plateformeSelectionneeProvider.notifier)
                      .choisir(valeur);
                }
              },
            ),
            const SizedBox(height: AppTokens.espaceS),
            _EditeurProfil(profil: profil),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              color: AppTokens.ambreAvertissement.withValues(alpha: 0.12),
              child: const Padding(
                padding: EdgeInsets.all(AppTokens.espaceM),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppTokens.ambreAvertissement),
                    SizedBox(width: AppTokens.espaceS),
                    Expanded(
                      child: Text(
                        'Les frais de plateforme changent : les valeurs sont '
                        'à personnaliser. Vérifiez les conditions actuelles '
                        'de la plateforme avant de compter sur cette marge.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceL),
            if (saisie) _CarteResultat(resultat: resultat),
            const SizedBox(height: AppTokens.espaceM),
            FilledButton.icon(
              key: const Key('bouton_ajouter_stock'),
              onPressed: () {
                // Reprend les valeurs saisies dans le formulaire d'article.
                final params = <String, String>{
                  if (parseMontant(_prixAchat.text) != null)
                    'prixAchat': _prixAchat.text,
                  if (parseMontant(_prixVente.text) != null)
                    'prixVente': _prixVente.text,
                  if (parseMontant(_fraisEnvoi.text) != null)
                    'envoi': _fraisEnvoi.text,
                  if (parseMontant(_autresFrais.text) != null)
                    'autres': _autresFrais.text,
                  'plateforme': profil.plateforme,
                };
                allerAjouterArticle(
                  context,
                  ref,
                  cible: Uri(
                    path: '/stock/nouveau',
                    queryParameters: params,
                  ).toString(),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter au stock'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte de résultat : marge nette, marge en % et retour sur investissement.
class _CarteResultat extends StatelessWidget {
  const _CarteResultat({required this.resultat});

  final ResultatCalcul resultat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = resultat.margeNette >= 0;
    final couleur = positive ? AppTokens.vertSucces : AppTokens.rougeErreur;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceL),
        child: Column(
          children: [
            Text('Marge nette', style: theme.textTheme.bodyMedium),
            Text(
              _formatEuros.format(resultat.margeNette),
              key: const Key('resultat_marge'),
              style: theme.textTheme.headlineSmall?.copyWith(color: couleur),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Indicateur(
                  cle: const Key('resultat_marge_pct'),
                  titre: 'Marge',
                  valeur: resultat.margePourcent == null
                      ? '—'
                      : '${_formatPourcent.format(resultat.margePourcent)} %',
                ),
                _Indicateur(
                  cle: const Key('resultat_roi'),
                  titre: 'ROI',
                  valeur: resultat.retourSurInvestissement == null
                      ? '—'
                      : '${_formatPourcent.format(resultat.retourSurInvestissement)} %',
                ),
                _Indicateur(
                  cle: const Key('resultat_frais'),
                  titre: 'Frais totaux',
                  valeur: _formatEuros.format(resultat.totalFrais),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Indicateur extends StatelessWidget {
  const _Indicateur({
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
    return Column(
      children: [
        Text(titre, style: theme.textTheme.bodySmall),
        Text(valeur, key: cle, style: theme.textTheme.titleSmall),
      ],
    );
  }
}

/// Modification en place des frais de la plateforme sélectionnée.
class _EditeurProfil extends ConsumerWidget {
  const _EditeurProfil({required this.profil});

  final ProfilFrais profil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ExpansionTile(
      key: const Key('editeur_profil'),
      tilePadding: EdgeInsets.zero,
      title: Text('Frais « ${profil.plateforme} »'),
      subtitle: Text(
        '${_formatPourcent.format(profil.pourcentage * 100)} % '
        '+ ${_formatEuros.format(profil.fixe)}',
      ),
      children: [
        _ChampProfil(
          key: const Key('champ_taux'),
          label: 'Frais en % du prix de vente',
          initiale: profil.pourcentage == 0
              ? ''
              : _formatPourcent.format(profil.pourcentage * 100),
          onChange: (v) {
            final taux = (parseMontant(v) ?? 0) / 100;
            majProfilFrais(ref, profil.copyWith(pourcentage: taux));
          },
        ),
        const SizedBox(height: AppTokens.espaceS),
        _ChampProfil(
          key: const Key('champ_fixe'),
          label: 'Frais fixes en €',
          initiale:
              profil.fixe == 0 ? '' : _formatPourcent.format(profil.fixe),
          onChange: (v) {
            majProfilFrais(ref, profil.copyWith(fixe: parseMontant(v) ?? 0));
          },
        ),
        const SizedBox(height: AppTokens.espaceS),
      ],
    );
  }
}

class _ChampProfil extends StatefulWidget {
  const _ChampProfil({
    super.key,
    required this.label,
    required this.initiale,
    required this.onChange,
  });

  final String label;
  final String initiale;
  final ValueChanged<String> onChange;

  @override
  State<_ChampProfil> createState() => _ChampProfilState();
}

class _ChampProfilState extends State<_ChampProfil> {
  late final TextEditingController _controleur;

  @override
  void initState() {
    super.initState();
    _controleur = TextEditingController(text: widget.initiale);
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controleur,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: widget.label),
      onChanged: widget.onChange,
    );
  }
}
