import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/page_placeholder.dart';

/// Écran « Calcul rapide » (accueil) — livré à l'étape 2.
class CalculPage extends StatelessWidget {
  const CalculPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icone: Icons.calculate_outlined,
      titre: 'Calcul rapide',
      etape: 2,
      description:
          'Prix d’achat, prix de revente visé, frais : la marge nette, '
          'la marge en % et le retour sur investissement s’afficheront '
          'instantanément, utilisables en 10 secondes en vide-grenier.',
    );
  }
}
