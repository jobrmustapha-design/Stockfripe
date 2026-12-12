import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../stock/application/stock_providers.dart';
import '../domain/calendrier_ventes.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatMois = DateFormat('MMMM yyyy', 'fr_FR');
final _formatJour = DateFormat('EEEE d MMMM', 'fr_FR');

String _majuscule(String texte) =>
    texte.isEmpty ? texte : texte[0].toUpperCase() + texte.substring(1);

/// Calendrier des ventes (étape 16, V7) : grille du mois, bénéfice
/// par jour, détail des ventes au tap. Navigation mois par mois,
/// jamais au-delà du mois courant.
class CalendrierPage extends ConsumerStatefulWidget {
  const CalendrierPage({super.key});

  @override
  ConsumerState<CalendrierPage> createState() => _CalendrierPageState();
}

class _CalendrierPageState extends ConsumerState<CalendrierPage> {
  late int _annee;
  late int _mois;
  int? _jourSelectionne;

  @override
  void initState() {
    super.initState();
    final maintenant = DateTime.now();
    _annee = maintenant.year;
    _mois = maintenant.month;
    _jourSelectionne = maintenant.day;
  }

  void _changerMois((int, int) cible) {
    setState(() {
      _annee = cible.$1;
      _mois = cible.$2;
      _jourSelectionne = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final maintenant = DateTime.now();
    final moisVentes = calculerMoisVentes(ventes, _annee, _mois);
    final grille = grilleMois(_annee, _mois);
    final peutAvancer = peutAvancerMois(_annee, _mois, maintenant);
    final jourChoisi = _jourSelectionne == null
        ? null
        : moisVentes.parJour[_jourSelectionne];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tableau-de-bord'),
        ),
        title: const TitreMarque('Calendrier des ventes'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('calendrier_precedent'),
                  tooltip: 'Mois précédent',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changerMois(moisPrecedent(_annee, _mois)),
                ),
                Expanded(
                  child: Text(
                    _majuscule(_formatMois.format(DateTime(_annee, _mois))),
                    key: const Key('calendrier_mois'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: const Key('calendrier_suivant'),
                  tooltip: 'Mois suivant',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: peutAvancer
                      ? () => _changerMois(moisSuivant(_annee, _mois))
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            _ResumeMois(moisVentes: moisVentes),
            const SizedBox(height: AppTokens.espaceM),
            Card(
              key: const Key('calendrier_grille'),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceS),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final jour in const [
                          'Lun',
                          'Mar',
                          'Mer',
                          'Jeu',
                          'Ven',
                          'Sam',
                          'Dim',
                        ])
                          Expanded(
                            child: Text(
                              jour,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: AppTokens.texteS,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.espaceS),
                    for (final semaine in grille)
                      Row(
                        children: [
                          for (final date in semaine)
                            Expanded(
                              child: date == null
                                  ? const SizedBox(height: 52)
                                  : _CaseJour(
                                      date: date,
                                      jourVentes: moisVentes.parJour[date.day],
                                      selectionne: _jourSelectionne == date.day,
                                      aujourdhui:
                                          date.year == maintenant.year &&
                                          date.month == maintenant.month &&
                                          date.day == maintenant.day,
                                      onTap: () => setState(
                                        () => _jourSelectionne = date.day,
                                      ),
                                    ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            if (_jourSelectionne != null) ...[
              Text(
                _majuscule(
                  _formatJour.format(
                    DateTime(_annee, _mois, _jourSelectionne!),
                  ),
                ),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              if (jourChoisi == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppTokens.espaceM),
                    child: Text('Aucune vente ce jour-là.'),
                  ),
                )
              else
                Card(
                  key: const Key('calendrier_ventes_jour'),
                  child: Column(
                    children: [
                      for (final v in jourChoisi.ventes)
                        ListTile(
                          leading: BadgePlateformeParNom(
                            nom: v.vente.plateforme.trim().isEmpty
                                ? 'Autre / en main propre'
                                : v.vente.plateforme,
                            taille: 36,
                          ),
                          title: Text(
                            v.article.nom,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            v.vente.plateforme.trim().isEmpty
                                ? 'Plateforme non renseignée'
                                : v.vente.plateforme,
                          ),
                          trailing: Text(
                            '${v.margeReelle >= 0 ? '+' : ''}'
                            '${_formatEuros.format(v.margeReelle)}',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: v.margeReelle >= 0
                                  ? AppTokens.vertSucces
                                  : AppTokens.rougeErreur,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Résumé du mois affiché : ventes, CA, bénéfice, meilleur jour.
class _ResumeMois extends StatelessWidget {
  const _ResumeMois({required this.moisVentes});

  final MoisVentes moisVentes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meilleur = moisVentes.meilleurJour;
    return Card(
      key: const Key('calendrier_resume'),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _ChiffreResume(
                  cle: const Key('calendrier_nb_ventes'),
                  titre: 'Ventes',
                  valeur: '${moisVentes.nombreVentes}',
                ),
                _ChiffreResume(
                  cle: const Key('calendrier_ca'),
                  titre: 'Chiffre d’affaires',
                  valeur: _formatEuros.format(moisVentes.chiffreAffaires),
                ),
                _ChiffreResume(
                  cle: const Key('calendrier_benefice'),
                  titre: 'Bénéfice',
                  valeur: _formatEuros.format(moisVentes.benefice),
                ),
              ],
            ),
            if (meilleur != null) ...[
              const SizedBox(height: AppTokens.espaceS),
              Row(
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: AppTokens.dorePremium,
                    size: 20,
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  Expanded(
                    child: Text(
                      'Meilleur jour : le ${meilleur.date.day} '
                      '(${_formatEuros.format(meilleur.benefice)}, '
                      '${meilleur.nombreVentes} vente(s))',
                      key: const Key('calendrier_meilleur_jour'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.espaceS),
                child: Text(
                  'Aucune vente ce mois-ci.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChiffreResume extends StatelessWidget {
  const _ChiffreResume({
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
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valeur,
              key: cle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(titre, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Une case du calendrier : numéro du jour, pastille si ventes,
/// bénéfice du jour en petit.
class _CaseJour extends StatelessWidget {
  const _CaseJour({
    required this.date,
    required this.jourVentes,
    required this.selectionne,
    required this.aujourdhui,
    required this.onTap,
  });

  final DateTime date;
  final JourVentes? jourVentes;
  final bool selectionne;
  final bool aujourdhui;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final aDesVentes = jourVentes != null;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: selectionne
            ? scheme.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.rayonM),
        child: InkWell(
          key: Key('calendrier_jour_${date.day}'),
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
          onTap: onTap,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.rayonM),
              border: aujourdhui
                  ? Border.all(color: scheme.primary, width: 1.6)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: aujourdhui || aDesVentes
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: aDesVentes
                        ? scheme.primary
                        : scheme.onSurface.withValues(alpha: 0.75),
                  ),
                ),
                if (aDesVentes) ...[
                  const SizedBox(height: 2),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: jourVentes!.benefice >= 0
                          ? AppTokens.vertSucces
                          : AppTokens.rougeErreur,
                      shape: BoxShape.circle,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${jourVentes!.benefice >= 0 ? '+' : ''}'
                      '${jourVentes!.benefice.round()} €',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: jourVentes!.benefice >= 0
                            ? AppTokens.vertSucces
                            : AppTokens.rougeErreur,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
