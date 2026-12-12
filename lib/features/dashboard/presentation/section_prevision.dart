import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/couleurs_metier.dart';
import '../domain/prevision_tresorerie.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Section « Prévision » du bilan (étape 16, V7) : valeur de revente
/// potentielle du stock, capital immobilisé, bénéfice attendu et
/// rythme d'écoulement estimé. Estimation indicative affichée.
class SectionPrevision extends StatelessWidget {
  const SectionPrevision({super.key, required this.prevision});

  final PrevisionTresorerie prevision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prévision', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        if (!prevision.aDuStock)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppTokens.espaceM),
              child: Text(
                'Aucun article en stock : la prévision apparaîtra dès '
                'que vous aurez des articles à vendre.',
              ),
            ),
          )
        else
          Card(
            key: const Key('section_prevision'),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.espaceM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _ChiffrePrevision(
                        cle: const Key('prevision_valeur'),
                        titre: 'Revente potentielle',
                        valeur: _formatEuros.format(
                          prevision.valeurReventePotentielle,
                        ),
                      ),
                      _ChiffrePrevision(
                        cle: const Key('prevision_capital'),
                        titre: 'Capital immobilisé',
                        valeur: _formatEuros.format(
                          prevision.capitalImmobilise,
                        ),
                      ),
                      _ChiffrePrevision(
                        cle: const Key('prevision_benefice'),
                        titre: 'Bénéfice attendu',
                        valeur: _formatEuros.format(prevision.beneficeAttendu),
                        couleur: prevision.beneficeAttendu >= 0
                            ? CouleursMetier.de(context).succes
                            : CouleursMetier.de(context).danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.espaceM),
                  _JaugeCapitalBenefice(prevision: prevision),
                  const SizedBox(height: AppTokens.espaceM),
                  Row(
                    children: [
                      const Icon(Icons.speed_outlined, size: 20),
                      const SizedBox(width: AppTokens.espaceS),
                      Expanded(
                        child: Text(
                          _texteRythme(prevision),
                          key: const Key('prevision_rythme'),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.espaceS),
                  Text(
                    'Estimation indicative : prix visés'
                    '${prevision.articlesSansPrixVise > 0 ? ' (${prevision.articlesSansPrixVise} article(s) sans prix visé estimé(s) à 1,4 × le prix d’achat)' : ''}, '
                    'frais de plateforme, envoi et cotisations selon '
                    'vos réglages. Le réel dépendra des prix de vente '
                    'effectifs.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.65,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _texteRythme(PrevisionTresorerie p) {
    final rythme = p.ventesParSemaine;
    final rythmeTexte = rythme == rythme.roundToDouble()
        ? '${rythme.round()}'
        : rythme.toStringAsFixed(1).replaceAll('.', ',');
    final semaines = p.semainesEcoulement;
    if (semaines == null) {
      return 'Rythme récent : aucune vente sur 4 semaines. '
          'Impossible d’estimer l’écoulement des '
          '${p.nombreActifs} article(s) en stock.';
    }
    return 'Rythme récent : $rythmeTexte vente(s)/semaine. '
        'Stock de ${p.nombreActifs} article(s) écoulé dans '
        '~${semaines.ceil()} semaine(s) à ce rythme.';
  }
}

class _ChiffrePrevision extends StatelessWidget {
  const _ChiffrePrevision({
    required this.cle,
    required this.titre,
    required this.valeur,
    this.couleur,
  });

  final Key cle;
  final String titre;
  final String valeur;
  final Color? couleur;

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
                color: couleur,
              ),
            ),
          ),
          Text(titre, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Barre segmentée animée : part du capital immobilisé vs bénéfice
/// attendu dans la valeur de revente potentielle.
class _JaugeCapitalBenefice extends StatelessWidget {
  const _JaugeCapitalBenefice({required this.prevision});

  final PrevisionTresorerie prevision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final capital = prevision.capitalImmobilise;
    final benefice = prevision.beneficeAttendu;
    final total = capital + (benefice > 0 ? benefice : 0);
    final partBenefice = total > 0 && benefice > 0 ? benefice / total : 0.0;
    final sansAnimation = MediaQuery.disableAnimationsOf(context);

    Widget barre(double part) {
      final flexBenefice = (part * 1000).round();
      return ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Row(
          children: [
            Expanded(
              flex: 1000 - flexBenefice,
              child: Container(
                height: 12,
                color: theme.colorScheme.primary.withValues(alpha: 0.35),
              ),
            ),
            if (flexBenefice > 0)
              Expanded(
                flex: flexBenefice,
                child: Container(height: 12, color: AppTokens.vertSucces),
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sansAnimation)
          barre(partBenefice)
        else
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: partBenefice),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, valeur, _) => barre(valeur),
          ),
        const SizedBox(height: AppTokens.espaceXs),
        Row(
          children: [
            _Legende(
              couleur: theme.colorScheme.primary.withValues(alpha: 0.35),
              texte: 'Capital',
            ),
            const SizedBox(width: AppTokens.espaceM),
            const _Legende(
              couleur: AppTokens.vertSucces,
              texte: 'Bénéfice attendu',
            ),
          ],
        ),
      ],
    );
  }
}

class _Legende extends StatelessWidget {
  const _Legende({required this.couleur, required this.texte});

  final Color couleur;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: couleur, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppTokens.espaceXs),
        Text(texte, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
