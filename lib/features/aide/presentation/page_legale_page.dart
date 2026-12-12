import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../domain/contenu_aide.dart';

/// Écran de page légale intégrée (étape 20, V10) : CGU ou politique
/// de confidentialité, lisible hors ligne, sections structurées.
class PageLegalePage extends StatelessWidget {
  const PageLegalePage({super.key, required this.page});

  final PageLegale page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: TitreMarque(page.titre),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Text(
              'Dernière mise à jour : $dateMajLegale',
              key: const Key('legale_date_maj'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text(page.introduction, style: theme.textTheme.bodyLarge),
            for (final section in page.sections) ...[
              const SizedBox(height: AppTokens.espaceL),
              Text(section.titre, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppTokens.espaceS),
              for (final paragraphe in section.paragraphes) ...[
                Text(paragraphe, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppTokens.espaceS),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
