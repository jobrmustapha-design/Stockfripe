import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/page_placeholder.dart';

/// Écran « Ventes » — livré à l'étape 3.
class VentesPage extends StatelessWidget {
  const VentesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icone: Icons.sell_outlined,
      titre: 'Ventes',
      etape: 3,
      description:
          'Marquez un article comme vendu : prix réel, date, frais réels '
          'et plateforme. La marge réelle se calculera automatiquement.',
    );
  }
}
