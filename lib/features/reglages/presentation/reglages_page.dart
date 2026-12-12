import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/page_placeholder.dart';

/// Écran « Réglages et abonnement » — livré aux étapes 5 et 6.
class ReglagesPage extends StatelessWidget {
  const ReglagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icone: Icons.settings_outlined,
      titre: 'Réglages',
      etape: 5,
      description:
          'Frais par plateforme (modifiables), export CSV des ventes, '
          'thème, politique de confidentialité, conditions d’utilisation '
          'et abonnement.',
    );
  }
}
