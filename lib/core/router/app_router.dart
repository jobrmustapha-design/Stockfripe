import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/abonnement/presentation/paywall_page.dart';
import '../../features/brocante/presentation/brocante_page.dart';
import '../../features/calcul/presentation/calcul_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/reglages/presentation/reglages_page.dart';
import '../../features/stock/presentation/article_form_page.dart';
import '../../features/stock/presentation/lot_form_page.dart';
import '../../features/stock/presentation/stock_page.dart';
import '../../features/ventes/presentation/ventes_page.dart';
import 'coquille_navigation.dart';

/// Routeur de l'application : une coquille à 5 onglets, un par écran
/// du cahier des charges. Les destinations pointent vers des pages
/// provisoires tant que leur étape n'est pas livrée.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/brocante',
        name: 'brocante',
        builder: (context, state) => const BrocantePage(),
      ),
      GoRoute(
        path: '/abonnement',
        name: 'abonnement',
        builder: (context, state) => const PaywallPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            CoquilleNavigation(shell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'calcul',
                builder: (context, state) => const CalculPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stock',
                name: 'stock',
                builder: (context, state) => const StockPage(),
                routes: [
                  GoRoute(
                    path: 'nouveau',
                    name: 'stock-nouveau',
                    builder: (context, state) => ArticleFormPage(
                      prefill: state.uri.queryParameters,
                    ),
                  ),
                  GoRoute(
                    path: 'lot',
                    name: 'stock-lot',
                    builder: (context, state) => const LotFormPage(),
                  ),
                  GoRoute(
                    path: ':id/modifier',
                    name: 'stock-modifier',
                    builder: (context, state) => ArticleFormPage(
                      articleId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ventes',
                name: 'ventes',
                builder: (context, state) => const VentesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tableau-de-bord',
                name: 'tableau-de-bord',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reglages',
                name: 'reglages',
                builder: (context, state) => const ReglagesPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
