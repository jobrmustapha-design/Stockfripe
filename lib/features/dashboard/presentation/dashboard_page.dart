import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/page_placeholder.dart';

/// Écran « Tableau de bord » — livré à l'étape 4.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icone: Icons.bar_chart_outlined,
      titre: 'Tableau de bord',
      etape: 4,
      description:
          'Bénéfice du mois et de l’année, chiffre d’affaires, nombre '
          'd’articles vendus, meilleures catégories, délai moyen de vente '
          'et valeur du stock, avec des graphiques simples.',
    );
  }
}
