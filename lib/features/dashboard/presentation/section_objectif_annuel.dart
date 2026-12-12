import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/objectif_annuel.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatPourcent = NumberFormat('0', 'fr_FR');

/// Section « Objectif annuel » du bilan (étape 22, V12) : jauge
/// animée du bénéfice net réel de l'année vers l'objectif choisi
/// dans Réglages, reste à faire et rythme mensuel nécessaire.
class SectionObjectifAnnuel extends StatelessWidget {
  const SectionObjectifAnnuel({super.key, required this.progression});

  final ProgressionObjectifAnnuel progression;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Objectif annuel', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          key: const Key('section_objectif_annuel'),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: !progression.actif
                ? Text(
                    'Définissez un objectif de bénéfice annuel dans '
                    'Réglages pour suivre votre progression ici '
                    '(0 = désactivé).',
                    style: theme.textTheme.bodyMedium,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              '${_formatEuros.format(progression.realiseNetReel)} '
                              'net réel sur '
                              '${_formatEuros.format(progression.objectif)}',
                              key: const Key('objectif_annuel_progression'),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            '${_formatPourcent.format(progression.pourcentage)} %',
                            key: const Key('objectif_annuel_pourcentage'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progression.fraction),
                        duration: sansAnimation
                            ? Duration.zero
                            : const Duration(milliseconds: 800),
                        curve: AppTokens.courbeSignature,
                        builder: (context, valeur, _) =>
                            LinearProgressIndicator(
                              key: const Key('objectif_annuel_jauge'),
                              value: valeur,
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(99),
                            ),
                      ),
                      const SizedBox(height: AppTokens.espaceS),
                      Text(
                        progression.atteint
                            ? 'Objectif annuel atteint, bravo !'
                            : 'Reste ${_formatEuros.format(progression.resteAFaire)} '
                                  'en ${progression.moisRestants} mois, soit '
                                  '${_formatEuros.format(progression.rythmeMensuelNecessaire)} '
                                  'net par mois.',
                        key: const Key('objectif_annuel_reste'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: progression.atteint
                              ? AppTokens.vertSucces
                              : null,
                          fontWeight: progression.atteint
                              ? FontWeight.w700
                              : null,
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
