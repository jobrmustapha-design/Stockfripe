import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/defis_hebdo.dart';
import 'widgets_animes.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

IconData _iconeDefi(TypeDefi type) => switch (type) {
  TypeDefi.ventes => Icons.sell_outlined,
  TypeDefi.dormants => Icons.restart_alt,
  TypeDefi.ajouts => Icons.add_box_outlined,
  TypeDefi.benefice => Icons.trending_up,
};

String _valeurLisible(DefiHebdo defi) {
  if (defi.type == TypeDefi.benefice) {
    return '${_formatEuros.format(defi.valeurActuelle)} / '
        '${_formatEuros.format(defi.cible)}';
  }
  return '${defi.valeurActuelle.round()} / ${defi.cible.round()} '
      '${defi.unite}';
}

/// Section « Défis de la semaine » du bilan (étape 16, V7) :
/// 3 défis déterministes, progression animée, badge quand réussi.
class SectionDefis extends StatelessWidget {
  const SectionDefis({super.key, required this.defis});

  final List<DefiHebdo> defis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Défis de la semaine', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppTokens.espaceS),
        Card(
          key: const Key('section_defis'),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceM),
            child: Column(
              children: [
                for (var i = 0; i < defis.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppTokens.espaceM),
                  _LigneDefi(defi: defis[i]),
                ],
                const SizedBox(height: AppTokens.espaceM),
                Text(
                  'Nouveaux défis chaque lundi, calculés sur vos '
                  'données réelles de la semaine.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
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

class _LigneDefi extends StatelessWidget {
  const _LigneDefi({required this.defi});

  final DefiHebdo defi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: defi.reussi
              ? AppTokens.vertSucces.withValues(alpha: 0.15)
              : scheme.primary.withValues(alpha: 0.12),
          child: Icon(
            defi.reussi ? Icons.emoji_events : _iconeDefi(defi.type),
            size: 20,
            color: defi.reussi ? AppTokens.vertSucces : scheme.primary,
          ),
        ),
        const SizedBox(width: AppTokens.espaceM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      defi.titre,
                      key: Key('defi_${defi.type.name}'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (defi.reussi)
                    Chip(
                      key: Key('defi_reussi_${defi.type.name}'),
                      avatar: const Icon(
                        Icons.check,
                        size: 16,
                        color: AppTokens.vertSucces,
                      ),
                      label: const Text('Réussi ✓'),
                      visualDensity: VisualDensity.compact,
                    )
                  else
                    Text(
                      _valeurLisible(defi),
                      key: Key('defi_progression_${defi.type.name}'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.espaceXs),
              Text(
                defi.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
              JaugeAnimee(
                progression: defi.progression,
                couleur: defi.reussi ? AppTokens.vertSucces : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
