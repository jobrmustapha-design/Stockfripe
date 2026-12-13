import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../abonnement/application/gating.dart';
import '../../notifications/presentation/notifications_page.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../application/profils_frais_provider.dart';
import '../domain/calcul_marge.dart';
import '../domain/prix_plancher.dart';
import '../domain/prix_psychologiques.dart';
import '../domain/verdict_marge.dart';
import '../../terrain/presentation/actions_rapides.dart';
import 'calculateur_envoi.dart';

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
  final _margeCible = TextEditingController();
  final _offreRecue = TextEditingController();
  bool _cibleEnPourcent = false;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _prixAchat,
      _prixVente,
      _fraisEnvoi,
      _autresFrais,
      _margeCible,
      _offreRecue,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _prixAchat.dispose();
    _prixVente.dispose();
    _fraisEnvoi.dispose();
    _autresFrais.dispose();
    _margeCible.dispose();
    _offreRecue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profils = ref.watch(profilsFraisProvider).value ?? profilsFraisDefaut;
    final nomPlateforme = ref.watch(plateformeSelectionneeProvider);
    final profil = profils.firstWhere(
      (p) => p.plateforme == nomPlateforme,
      // Plateforme personnalisée/nouvelle sans profil en base : frais 0
      // jusqu'à réglage dans Mes plateformes.
      orElse: () =>
          ProfilFrais(plateforme: nomPlateforme, pourcentage: 0, fixe: 0),
    );

    final entree = EntreeCalcul(
      prixAchat: parseMontant(_prixAchat.text) ?? 0,
      prixVente: parseMontant(_prixVente.text) ?? 0,
      fraisEnvoi: parseMontant(_fraisEnvoi.text) ?? 0,
      autresFrais: parseMontant(_autresFrais.text) ?? 0,
      profil: profil,
    );
    final resultat = calculerMarge(entree);
    final tauxCotisations = ref.watch(cotisationsProvider).taux;
    final cibleSaisie = parseMontant(_margeCible.text) ?? 0;
    final cible = _cibleEnPourcent
        ? CibleMarge.pourcentage(cibleSaisie / 100)
        : CibleMarge.montant(cibleSaisie);
    final saisie =
        _prixVente.text.trim().isNotEmpty || _prixAchat.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const TitreMarque('Calcul rapide'),
        actions: [
          IconButton(
            key: const Key('bouton_recherche_globale'),
            icon: const Icon(Icons.search),
            tooltip: 'Recherche globale',
            onPressed: () => context.go('/recherche'),
          ),
          const ClocheNotifications(),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Marge en direct, toujours visible : au-dessus du clavier on
            // ne voit plus la carte de résultat, tout en bas de la liste.
            _BandeauMargeEnDirect(resultat: resultat, saisie: saisie),
            Expanded(
              child: ListView(
                // Formulaire court : on construit tout le contenu. Le
                // bandeau fixe réduit la hauteur visible ; sans cela, des
                // éléments proches du bas (frais, avertissement) ne seraient
                // plus construits tant qu'on n'a pas défilé.
                scrollCacheExtent: const ScrollCacheExtent.pixels(1500),
                // Faire défiler la liste ferme le clavier : on lit le résultat.
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppTokens.espaceM),
                children: [
                  TextField(
                    key: const Key('champ_prix_achat'),
                    controller: _prixAchat,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Prix d’achat',
                      suffixText: '€',
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                  TextField(
                    key: const Key('champ_prix_vente'),
                    controller: _prixVente,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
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
                          textInputAction: TextInputAction.next,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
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
                          textInputAction: TextInputAction.done,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Autres frais',
                            suffixText: '€',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                  SelecteurPlateforme(
                    key: const Key('choix_plateforme'),
                    valeur: profil.plateforme,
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
                  // Rappel discret (et non plus un gros bloc coloré qui repoussait
                  // le résultat hors de l'écran).
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.espaceXs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: CouleursMetier.de(context).alerte,
                        ),
                        const SizedBox(width: AppTokens.espaceS),
                        Expanded(
                          child: Text(
                            'Les frais de plateforme changent : les valeurs sont '
                            'à personnaliser. Vérifiez les conditions actuelles '
                            'de la plateforme avant de compter sur cette marge.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceL),
                  const ActionsRapides(),
                  const SizedBox(height: AppTokens.espaceL),
                  if (saisie)
                    _CarteResultat(
                      resultat: resultat,
                      prixVente: entree.prixVente,
                      tauxCotisations: tauxCotisations,
                    ),
                  if (entree.prixVente > 0) ...[
                    const SizedBox(height: AppTokens.espaceM),
                    _SuggestionsPrixPsychologiques(
                      suggestions: suggestionsPrixPsychologiques(entree),
                      onChoisir: (prix) {
                        _prixVente.text = prix
                            .toStringAsFixed(2)
                            .replaceAll('.', ',');
                      },
                    ),
                  ],
                  const SizedBox(height: AppTokens.espaceL),
                  _OutilsNegociation(
                    entree: entree,
                    profil: profil,
                    tauxCotisations: tauxCotisations,
                    cible: cible,
                    controleurCible: _margeCible,
                    controleurOffre: _offreRecue,
                    cibleEnPourcent: _cibleEnPourcent,
                    onCibleEnPourcent: (v) =>
                        setState(() => _cibleEnPourcent = v),
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                  CalculateurEnvoi(
                    onUtiliser: (prix) {
                      _fraisEnvoi.text = prix
                          .toStringAsFixed(2)
                          .replaceAll('.', ',');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Frais d’envoi remplis avec l’estimation '
                            'indicative choisie.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppTokens.espaceM),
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
                  const SizedBox(height: AppTokens.espaceM),
                  OutlinedButton.icon(
                    key: const Key('bouton_brocante_calcul'),
                    onPressed: () => context.go('/brocante'),
                    icon: const Icon(Icons.storefront_outlined),
                    label: const Text('Mode brocante'),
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

/// Bandeau de marge en direct, fixé en haut de l'écran : le chiffre clé
/// reste visible pendant la saisie, avec un verdict lisible (icône + mot,
/// jamais la couleur seule).
class _BandeauMargeEnDirect extends StatelessWidget {
  const _BandeauMargeEnDirect({required this.resultat, required this.saisie});

  final ResultatCalcul resultat;
  final bool saisie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final couleurs = CouleursMetier.de(context);

    if (!saisie) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.espaceM,
          AppTokens.espaceS,
          AppTokens.espaceM,
          0,
        ),
        child: Row(
          children: [
            Icon(
              Icons.calculate_outlined,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            const SizedBox(width: AppTokens.espaceS),
            Expanded(
              child: Text(
                'Saisissez vos prix : la marge s’affiche ici en direct.',
                key: const Key('marge_en_direct_vide'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final verdict = verdictMarge(
      margeNette: resultat.margeNette,
      margePourcent: resultat.margePourcent,
    );
    final couleur = switch (verdict) {
      VerdictMarge.perte => couleurs.danger,
      VerdictMarge.faible => couleurs.alerte,
      VerdictMarge.correcte => theme.colorScheme.primary,
      VerdictMarge.bonne => couleurs.succes,
    };
    final icone = switch (verdict) {
      VerdictMarge.perte => Icons.trending_down,
      VerdictMarge.faible => Icons.remove_circle_outline,
      VerdictMarge.correcte => Icons.check_circle_outline,
      VerdictMarge.bonne => Icons.verified_outlined,
    };
    final pourcent = resultat.margePourcent;
    final texteMarge = _formatEuros.format(resultat.margeNette);
    final description =
        'Marge nette $texteMarge, ${verdict.libelle}'
        '${pourcent == null ? '' : ', ${_formatPourcent.format(pourcent)} % du prix de vente'}.';

    return Semantics(
      liveRegion: true,
      container: true,
      excludeSemantics: true,
      label: description,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.espaceM,
          AppTokens.espaceS,
          AppTokens.espaceM,
          0,
        ),
        child: AnimatedContainer(
          duration: AppTokens.dureeRapide,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.espaceM,
            vertical: AppTokens.espaceS,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTokens.rayonL),
            border: Border.all(color: couleur, width: 1.5),
            boxShadow: AppTokens.ombreCarte(sombre),
          ),
          child: Row(
            children: [
              Icon(icone, color: couleur, size: 28),
              const SizedBox(width: AppTokens.espaceS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      verdict.libelle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: couleur,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        texteMarge,
                        key: const Key('marge_en_direct'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: couleur,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (pourcent != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatPourcent.format(pourcent)} %',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text('du prix de vente', style: theme.textTheme.bodySmall),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte de résultat : marge nette, marge en % et retour sur investissement.
class _CarteResultat extends StatelessWidget {
  const _CarteResultat({
    required this.resultat,
    required this.prixVente,
    required this.tauxCotisations,
  });

  final ResultatCalcul resultat;
  final double prixVente;
  final double tauxCotisations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = resultat.margeNette >= 0;
    final couleur = positive ? AppTokens.limeAccent : AppTokens.rougeClair;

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
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceL),
        child: Column(
          children: [
            Text(
              'Marge nette',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.creme.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              _formatEuros.format(resultat.margeNette),
              key: const Key('resultat_marge'),
              style: theme.textTheme.headlineSmall?.copyWith(color: couleur),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Text(
              'Après cotisations estimées '
              '(${_formatPourcent.format(tauxCotisations * 100)} %) : '
              '${_formatEuros.format(margeApresCotisations(margeNette: resultat.margeNette, prixVente: prixVente, tauxCotisations: tauxCotisations))}',
              key: const Key('resultat_apres_cotisations'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.creme,
                fontWeight: FontWeight.w600,
              ),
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

/// Suggestions d'arrondi vendeur (étape 19, V9) : prix charme / rond
/// autour du prix visé, marge recalculée, application en 1 tap.
class _SuggestionsPrixPsychologiques extends StatelessWidget {
  const _SuggestionsPrixPsychologiques({
    required this.suggestions,
    required this.onChoisir,
  });

  final List<SuggestionPrix> suggestions;
  final ValueChanged<double> onChoisir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Card(
      key: const Key('suggestions_prix_psychologiques'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sell_outlined, size: 20),
                const SizedBox(width: AppTokens.espaceS),
                Text('Prix psychologiques', style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: AppTokens.espaceXs),
            Text(
              'Des arrondis qui vendent mieux, marge recalculée. '
              'Touchez pour appliquer.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                for (final s in suggestions)
                  ActionChip(
                    key: Key('prix_psycho_${s.prix.toStringAsFixed(2)}'),
                    label: Text(
                      '${_formatEuros.format(s.prix)} · marge '
                      '${_formatEuros.format(s.margeNette)}',
                    ),
                    onPressed: () => onChoisir(s.prix),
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
        Text(
          titre,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppTokens.creme.withValues(alpha: 0.8),
          ),
        ),
        Text(
          valeur,
          key: cle,
          style: theme.textTheme.titleSmall?.copyWith(color: AppTokens.creme),
        ),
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
          initiale: profil.fixe == 0 ? '' : _formatPourcent.format(profil.fixe),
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

/// Outils de négociation (étape 10) : prix plancher, prix d'achat
/// maximum et simulateur d'offre reçue, après cotisations estimées.
class _OutilsNegociation extends StatelessWidget {
  const _OutilsNegociation({
    required this.entree,
    required this.profil,
    required this.tauxCotisations,
    required this.cible,
    required this.controleurCible,
    required this.controleurOffre,
    required this.cibleEnPourcent,
    required this.onCibleEnPourcent,
  });

  final EntreeCalcul entree;
  final ProfilFrais profil;
  final double tauxCotisations;
  final CibleMarge cible;
  final TextEditingController controleurCible;
  final TextEditingController controleurOffre;
  final bool cibleEnPourcent;
  final ValueChanged<bool> onCibleEnPourcent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plancher = prixPlancher(
      prixAchat: entree.prixAchat,
      fraisEnvoi: entree.fraisEnvoi,
      autresFrais: entree.autresFrais,
      profil: profil,
      tauxCotisations: tauxCotisations,
      cible: cible,
    );
    final achatMax = entree.prixVente > 0
        ? prixAchatMaximum(
            prixVenteVise: entree.prixVente,
            fraisEnvoi: entree.fraisEnvoi,
            autresFrais: entree.autresFrais,
            profil: profil,
            tauxCotisations: tauxCotisations,
            cible: cible,
          )
        : null;
    final offre = parseMontant(controleurOffre.text);
    final resultatOffre = offre == null
        ? null
        : simulerOffre(
            offre: offre,
            prixAchat: entree.prixAchat,
            fraisEnvoi: entree.fraisEnvoi,
            autresFrais: entree.autresFrais,
            profil: profil,
            tauxCotisations: tauxCotisations,
            cible: cible,
          );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Négociation', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('champ_marge_cible'),
                    controller: controleurCible,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Marge cible',
                      suffixText: cibleEnPourcent ? '%' : '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                SegmentedButton<bool>(
                  key: const Key('cible_unite'),
                  segments: const [
                    ButtonSegment(value: false, label: Text('€')),
                    ButtonSegment(value: true, label: Text('%')),
                  ],
                  selected: {cibleEnPourcent},
                  onSelectionChanged: (choix) => onCibleEnPourcent(choix.first),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            _LigneNegociation(
              cle: const Key('prix_plancher'),
              titre: 'Prix de vente minimum (plancher)',
              valeur: plancher == null
                  ? 'Impossible avec ces taux'
                  : _formatEuros.format(plancher),
            ),
            _LigneNegociation(
              cle: const Key('prix_achat_max'),
              titre: 'Prix d’achat maximum au prix visé',
              valeur: achatMax == null ? '—' : _formatEuros.format(achatMax),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_offre_recue'),
              controller: controleurOffre,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Offre reçue d’un acheteur',
                suffixText: '€',
              ),
            ),
            if (resultatOffre != null) ...[
              const SizedBox(height: AppTokens.espaceS),
              Text(
                resultatOffre.cibleAtteinte
                    ? 'Accepter : marge après cotisations '
                          '${_formatEuros.format(resultatOffre.margeApresCotisations)}, '
                          'cible atteinte.'
                    : 'Refuser ou contre-proposer'
                          '${resultatOffre.contreProposition == null ? '' : ' ${_formatEuros.format(resultatOffre.contreProposition)}'}'
                          ' : marge après cotisations '
                          '${_formatEuros.format(resultatOffre.margeApresCotisations)}, '
                          'sous la cible.',
                key: const Key('verdict_offre'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: resultatOffre.cibleAtteinte
                      ? AppTokens.vertSucces
                      : AppTokens.rougeErreur,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppTokens.espaceS),
            Text(
              'Cotisations estimées à '
              '${_formatPourcent.format(tauxCotisations * 100)} % du prix '
              'de vente (réglable dans Réglages). Indicatif, pas un '
              'conseil fiscal.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _LigneNegociation extends StatelessWidget {
  const _LigneNegociation({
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.espaceXs),
      child: Row(
        children: [
          Expanded(child: Text(titre, style: theme.textTheme.bodyMedium)),
          Text(
            valeur,
            key: cle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
