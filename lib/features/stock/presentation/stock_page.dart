import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/page_placeholder.dart';

/// Écran « Stock » — livré à l'étape 3.
class StockPage extends StatelessWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PagePlaceholder(
      icone: Icons.inventory_2_outlined,
      titre: 'Stock',
      etape: 3,
      description:
          'Tous vos articles : photo, catégorie, date et prix d’achat, '
          'statut (en stock, en vente, vendu). Recherche, filtres, tri, '
          'ajout, modification et suppression.',
    );
  }
}
