import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../../../core/widgets/design_pro.dart';
import '../domain/performance.dart';
import 'graphiques_pro.dart';
import 'widgets_animes.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDecimale = NumberFormat('0.0', 'fr_FR');

/// Convertit les ventes de la base en lignes de calcul de performance.
List<LigneVente> lignesDepuisVentes(List<VenteAvecArticle> ventes) => [
  for (final v in ventes)
    LigneVente(
      date: v.vente.dateVente,
      prixVente: v.vente.prixReel,
      coutAchat: v.article.prixAchat,
      frais: v.vente.fraisReels,
    ),
];

/// Section « Performance » du tableau de bord : sélecteur de période,
/// bénéfice net avec courbe, et six indicateurs comparés à la période
/// précédente (à durée écoulée égale).
class SectionPerformance extends StatefulWidget {
  const SectionPerformance({
    super.key,
    required this.ventes,
    required this.maintenant,
  });

  final List<VenteAvecArticle> ventes;
  final DateTime maintenant;

  @override
  State<SectionPerformance> createState() => _SectionPerformanceState();
}

class _SectionPerformanceState extends State<SectionPerformance> {
  Periode _periode = Periode.mois;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final perf = calculerPerformance(
      lignesDepuisVentes(widget.ventes),
      _periode,
      widget.maintenant,
    );
    final c = perf.courant;
    final compare = perf.precedent != null;

    final styleValeur = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    TextStyle? styleSigne(double valeur) => valeur < 0
        ? styleValeur?.copyWith(color: couleurs.danger)
        : styleValeur;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitreSection(
          titre: 'Performance',
          sousTitre: compare
              ? '${_periode.libelleLong} · comparé à la période précédente, '
                    'à durée écoulée égale'
              : '${_periode.libelleLong} · sans comparaison',
        ),
        SelecteurPeriode(
          valeur: _periode,
          onChanged: (p) => setState(() => _periode = p),
        ),
        const SizedBox(height: AppTokens.espaceM),
        _CarteBeneficeNet(perf: perf, comparer: compare),
        const SizedBox(height: AppTokens.espaceM),
        _LigneKpi(
          gauche: _CarteKpi(
            icone: Icons.payments_outlined,
            titre: 'Chiffre d’affaires',
            valeurTexte: _formatEuros.format(c.chiffreAffaires),
            valeur: CompteurEurosAnime(
              valeur: c.chiffreAffaires,
              cleTexte: const Key('perf_ca'),
              style: styleValeur,
            ),
            tendance: compare
                ? _tendance(
                    perf.variationChiffreAffaires,
                    formatEcart: _formatEuros.format,
                  )
                : null,
            comparer: compare,
          ),
          droite: _CarteKpi(
            icone: Icons.shopping_bag_outlined,
            titre: 'Nombre de ventes',
            valeurTexte: '${c.nombreVentes}',
            valeur: CompteurEntierAnime(
              valeur: c.nombreVentes,
              cleTexte: const Key('perf_ventes'),
              style: styleValeur,
            ),
            tendance: compare
                ? _tendance(
                    perf.variationVentes,
                    formatEcart: (e) => e.round().toString(),
                  )
                : null,
            comparer: compare,
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
        _LigneKpi(
          gauche: _CarteKpi(
            icone: Icons.percent,
            titre: 'Marge nette',
            valeurTexte: c.margeNette == null
                ? 'non disponible'
                : CompteurPourcentAnime.formater(c.margeNette!),
            valeur: c.margeNette == null
                ? Text('—', key: const Key('perf_marge'), style: styleValeur)
                : CompteurPourcentAnime(
                    valeur: c.margeNette!,
                    cleTexte: const Key('perf_marge'),
                    style: styleSigne(c.margeNette!),
                  ),
            tendance: compare
                ? _tendance(
                    perf.variationMargeNette,
                    formatEcart: (e) =>
                        '${_formatDecimale.format(e * 100)} pts',
                    enPoints: true,
                  )
                : null,
            comparer: compare,
          ),
          droite: _CarteKpi(
            icone: Icons.trending_up,
            titre: 'Retour sur achats (ROI)',
            valeurTexte: c.roi == null
                ? 'non disponible'
                : CompteurPourcentAnime.formater(c.roi!),
            valeur: c.roi == null
                ? Text('—', key: const Key('perf_roi'), style: styleValeur)
                : CompteurPourcentAnime(
                    valeur: c.roi!,
                    cleTexte: const Key('perf_roi'),
                    style: styleSigne(c.roi!),
                  ),
            tendance: compare
                ? _tendance(
                    perf.variationRoi,
                    formatEcart: (e) =>
                        '${_formatDecimale.format(e * 100)} pts',
                    enPoints: true,
                  )
                : null,
            comparer: compare,
          ),
        ),
        const SizedBox(height: AppTokens.espaceM),
        _LigneKpi(
          gauche: _CarteKpi(
            icone: Icons.sell_outlined,
            titre: 'Panier moyen',
            valeurTexte: c.panierMoyen == null
                ? 'non disponible'
                : _formatEuros.format(c.panierMoyen!),
            valeur: c.panierMoyen == null
                ? Text('—', key: const Key('perf_panier'), style: styleValeur)
                : CompteurEurosAnime(
                    valeur: c.panierMoyen!,
                    cleTexte: const Key('perf_panier'),
                    style: styleValeur,
                  ),
            tendance: compare
                ? _tendance(
                    perf.variationPanierMoyen,
                    formatEcart: _formatEuros.format,
                  )
                : null,
            comparer: compare,
          ),
          droite: _CarteKpi(
            icone: Icons.receipt_long_outlined,
            titre: 'Frais payés',
            valeurTexte: _formatEuros.format(c.frais),
            valeur: CompteurEurosAnime(
              valeur: c.frais,
              cleTexte: const Key('perf_frais'),
              style: styleValeur,
            ),
            tendance: compare
                ? _tendance(
                    perf.variationFrais,
                    formatEcart: _formatEuros.format,
                  )
                : null,
            comparer: compare,
            // Des frais en hausse sont une mauvaise nouvelle.
            hausseEstMauvaise: true,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Sélecteur de période
// ---------------------------------------------------------------------

/// Sélecteur segmenté Mois / 3 mois / Année / Tout.
class SelecteurPeriode extends StatelessWidget {
  const SelecteurPeriode({
    super.key,
    required this.valeur,
    required this.onChanged,
  });

  final Periode valeur;
  final ValueChanged<Periode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final sombre = theme.brightness == Brightness.dark;
    // Pastille suivant la nuance de bleu choisie dans les réglages.
    final fondActif =
        theme.chipTheme.selectedColor ??
        (sombre
            ? AppTokens.pastilleOngletActifSombre
            : AppTokens.pastilleOngletActifClair);
    return Semantics(
      container: true,
      label: 'Période d’analyse',
      child: Container(
        padding: const EdgeInsets.all(AppTokens.espaceXs),
        decoration: BoxDecoration(
          color: couleurs.surfaceHaute,
          borderRadius: BorderRadius.circular(AppTokens.rayonL),
        ),
        child: Row(
          children: [
            for (final p in Periode.values)
              Expanded(
                child: _PastillePeriode(
                  periode: p,
                  choisie: p == valeur,
                  fondActif: fondActif,
                  onTap: () => onChanged(p),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PastillePeriode extends StatelessWidget {
  const _PastillePeriode({
    required this.periode,
    required this.choisie,
    required this.fondActif,
    required this.onTap,
  });

  final Periode periode;
  final bool choisie;
  final Color fondActif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: choisie,
      label: periode.libelleLong,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('periode_${periode.name}'),
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppTokens.dureeRapide,
            constraints: const BoxConstraints(
              minHeight: AppTokens.cibleTactileMin,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.espaceXs),
            decoration: BoxDecoration(
              color: choisie ? fondActif : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTokens.rayonM),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                periode.libelleCourt,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: choisie ? FontWeight.w800 : FontWeight.w600,
                  color: choisie
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Tendances
// ---------------------------------------------------------------------

typedef _Tendance = ({String texte, SensVariation sens});

_Tendance? _tendance(
  Variation? variation, {
  required String Function(double) formatEcart,
  bool enPoints = false,
}) {
  if (variation == null) return null;
  if (variation.sens == SensVariation.stable) {
    return (texte: 'Stable', sens: SensVariation.stable);
  }
  final signe = variation.ecart > 0 ? '+' : '−';
  if (enPoints) {
    return (
      texte: '$signe${_formatDecimale.format(variation.ecart.abs() * 100)} pts',
      sens: variation.sens,
    );
  }
  final ratio = variation.ratio;
  if (ratio != null) {
    final pourcent = (ratio.abs() * 100).round();
    if (pourcent == 0) return (texte: 'Stable', sens: SensVariation.stable);
    return (texte: '$signe$pourcent %', sens: variation.sens);
  }
  return (
    texte: '$signe${formatEcart(variation.ecart.abs())}',
    sens: variation.sens,
  );
}

String _lireTendance(_Tendance? t, {required bool comparer}) {
  if (!comparer) return '';
  if (t == null) return ' Pas de comparaison disponible.';
  if (t.sens == SensVariation.stable) {
    return ' Stable par rapport à la période précédente.';
  }
  final mot = t.sens == SensVariation.hausse ? 'hausse' : 'baisse';
  return ' En $mot de ${t.texte.substring(1)} par rapport à la période précédente.';
}

class _PastilleTendance extends StatelessWidget {
  const _PastilleTendance({
    required this.tendance,
    this.hausseEstMauvaise = false,
  });

  final _Tendance? tendance;
  final bool hausseEstMauvaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final t = tendance;
    if (t == null) {
      return Text(
        '—',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      );
    }
    final bon = hausseEstMauvaise
        ? t.sens == SensVariation.baisse
        : t.sens == SensVariation.hausse;
    final couleur = t.sens == SensVariation.stable
        ? theme.colorScheme.onSurface.withValues(alpha: 0.7)
        : bon
        ? couleurs.succes
        : couleurs.danger;
    final icone = switch (t.sens) {
      SensVariation.hausse => Icons.arrow_upward,
      SensVariation.baisse => Icons.arrow_downward,
      SensVariation.stable => Icons.remove,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: couleur),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            t.texte,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: couleur,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Cartes
// ---------------------------------------------------------------------

class _PuceIcone extends StatelessWidget {
  const _PuceIcone(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final primaire = Theme.of(context).colorScheme.primary;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: primaire.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icone, size: 18, color: primaire),
    );
  }
}

class _LigneKpi extends StatelessWidget {
  const _LigneKpi({required this.gauche, required this.droite});

  final Widget gauche;
  final Widget droite;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: gauche),
          const SizedBox(width: AppTokens.espaceM),
          Expanded(child: droite),
        ],
      ),
    );
  }
}

class _CarteKpi extends StatelessWidget {
  const _CarteKpi({
    required this.icone,
    required this.titre,
    required this.valeurTexte,
    required this.valeur,
    required this.tendance,
    required this.comparer,
    this.hausseEstMauvaise = false,
  });

  final IconData icone;
  final String titre;

  /// Valeur en clair, lue par les lecteurs d'écran.
  final String valeurTexte;

  /// Valeur affichée (compteur animé).
  final Widget valeur;
  final _Tendance? tendance;
  final bool comparer;
  final bool hausseEstMauvaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          '$titre : $valeurTexte.${_lireTendance(tendance, comparer: comparer)}',
      child: _Carte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PuceIcone(icone),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(
                    titre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: valeur,
            ),
            const SizedBox(height: AppTokens.espaceXs),
            SizedBox(
              height: 20,
              child: comparer
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: _PastilleTendance(
                        tendance: tendance,
                        hausseEstMauvaise: hausseEstMauvaise,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteBeneficeNet extends StatelessWidget {
  const _CarteBeneficeNet({required this.perf, required this.comparer});

  final PerformancePeriode perf;
  final bool comparer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = CouleursMetier.de(context);
    final benefice = perf.courant.benefice;
    final tendance = comparer
        ? _tendance(perf.variationBenefice, formatEcart: _formatEuros.format)
        : null;
    final styleGrand = theme.textTheme.headlineSmall?.copyWith(
      color: benefice < 0 ? couleurs.danger : theme.colorScheme.onSurface,
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Bénéfice net : ${_formatEuros.format(benefice)}, '
          '${perf.courant.nombreVentes} vente(s).'
          '${_lireTendance(tendance, comparer: comparer)}',
      child: _Carte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _PuceIcone(Icons.account_balance_wallet_outlined),
                const SizedBox(width: AppTokens.espaceS),
                Expanded(
                  child: Text(
                    'Bénéfice net',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (comparer)
                  Flexible(child: _PastilleTendance(tendance: tendance)),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CompteurEurosAnime(
                valeur: benefice,
                cleTexte: const Key('perf_benefice'),
                style: styleGrand,
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            SparklineBenefices(
              valeurs: perf.serieBenefice,
              couleur: theme.colorScheme.primary,
              hauteur: 56,
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte standard : `Card` du thème avec remplissage interne cohérent.
class _Carte extends StatelessWidget {
  const _Carte({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: child,
      ),
    );
  }
}
