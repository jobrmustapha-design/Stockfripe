import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Page provisoire affichée tant que l'écran réel n'est pas livré.
///
/// Elle annonce le contenu à venir et l'étape du plan qui le livrera,
/// afin que la structure de l'application soit visible et navigable
/// dès l'étape 1 (démo web incluse).
class PagePlaceholder extends StatelessWidget {
  const PagePlaceholder({
    super.key,
    required this.icone,
    required this.titre,
    required this.etape,
    required this.description,
  });

  /// Icône illustrant l'écran.
  final IconData icone;

  /// Nom de l'écran.
  final String titre;

  /// Numéro de l'étape du plan qui livrera l'écran réel.
  final int etape;

  /// Résumé de ce que l'écran permettra de faire.
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.espaceL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icone, size: 72, color: theme.colorScheme.primary),
                const SizedBox(height: AppTokens.espaceL),
                Text(titre, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppTokens.espaceS),
                Chip(
                  label: Text('Arrive à l’étape $etape'),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(height: AppTokens.espaceL),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
