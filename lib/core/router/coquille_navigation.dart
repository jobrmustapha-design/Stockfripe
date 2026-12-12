import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/publicite/presentation/banniere_publicite.dart';

/// Coquille de navigation principale : barre de navigation à 5 onglets
/// (Calcul, Stock, Ventes, Bilan, Réglages), utilisable d'une main
/// en bas d'écran. La bannière publicitaire maison (version gratuite
/// uniquement) vit au-dessus de la barre, hors paywall et brocante.
class CoquilleNavigation extends StatelessWidget {
  const CoquilleNavigation({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // Bannière uniquement sur les écrans racines des onglets : jamais
    // par-dessus un formulaire ou un écran poussé (boutons masqués).
    final chemin = GoRouterState.of(context).uri.path;
    const racines = {'/', '/stock', '/ventes', '/tableau-de-bord', '/reglages'};
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (racines.contains(chemin)) const BannierePublicite(),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate),
                label: 'Calcul',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Stock',
              ),
              NavigationDestination(
                icon: Icon(Icons.sell_outlined),
                selectedIcon: Icon(Icons.sell),
                label: 'Ventes',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Bilan',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Réglages',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
