import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/calcul_envoi.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Section repliable « Calculateur d'envoi » du Calcul rapide
/// (étape 15, V6) : poids + type -> estimations indicatives par
/// transporteur FR, bouton pour remplir les frais d'envoi du calcul.
class CalculateurEnvoi extends StatefulWidget {
  const CalculateurEnvoi({super.key, required this.onUtiliser});

  /// Appelé avec le prix choisi pour remplir le champ frais d'envoi.
  final ValueChanged<double> onUtiliser;

  @override
  State<CalculateurEnvoi> createState() => _CalculateurEnvoiState();
}

class _CalculateurEnvoiState extends State<CalculateurEnvoi> {
  final _poids = TextEditingController();
  TypeEnvoi _type = TypeEnvoi.colis;

  @override
  void dispose() {
    _poids.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grammes = poidsEnGrammes(_poids.text);
    final estimations = grammes == null
        ? const <EstimationEnvoi>[]
        : estimerEnvoi(poidsGrammes: grammes, type: _type);

    return Card(
      child: ExpansionTile(
        key: const Key('calculateur_envoi'),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppTokens.espaceM),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppTokens.espaceM,
          0,
          AppTokens.espaceM,
          AppTokens.espaceM,
        ),
        leading: const Icon(Icons.local_shipping_outlined),
        title: const Text('Calculateur d’envoi'),
        subtitle: const Text('Estimation indicative selon le poids'),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('envoi_poids'),
                  controller: _poids,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Poids du colis',
                    hintText: '500 ou 0,5 kg',
                    suffixText: 'g / kg',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppTokens.espaceM),
              SegmentedButton<TypeEnvoi>(
                key: const Key('envoi_type'),
                segments: [
                  for (final t in TypeEnvoi.values)
                    ButtonSegment(value: t, label: Text(t.libelle)),
                ],
                selected: {_type},
                onSelectionChanged: (choix) =>
                    setState(() => _type = choix.first),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.espaceS),
          if (_poids.text.trim().isNotEmpty && grammes == null)
            Text(
              'Poids illisible : saisissez par exemple 500, 500 g ou 0,5 kg.',
              key: const Key('envoi_poids_invalide'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTokens.rougeErreur,
              ),
            )
          else if (grammes != null && estimations.isEmpty)
            Text(
              'Aucune estimation pour ce poids en ${_type.libelle.toLowerCase()} '
              '(hors grille indicative).',
              key: const Key('envoi_hors_grille'),
              style: theme.textTheme.bodySmall,
            ),
          for (final estimation in estimations)
            ListTile(
              key: Key('envoi_estimation_${estimation.transporteur}'),
              contentPadding: EdgeInsets.zero,
              title: Text(estimation.transporteur),
              subtitle: Text(
                'Jusqu’à ${estimation.poidsMaxGrammes >= 1000 ? '${estimation.poidsMaxGrammes / 1000} kg' : '${estimation.poidsMaxGrammes} g'}'
                '${estimation.note == null ? '' : ' · ${estimation.note}'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatEuros.format(estimation.prix),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppTokens.espaceS),
                  OutlinedButton(
                    key: Key('envoi_utiliser_${estimation.transporteur}'),
                    onPressed: () => widget.onUtiliser(estimation.prix),
                    child: const Text('Utiliser'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppTokens.espaceS),
          Text(
            mentionTarifsIndicatifs,
            key: const Key('envoi_mention_indicative'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTokens.ambreAvertissement,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
