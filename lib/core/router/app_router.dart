import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/abonnement/presentation/gestion_abonnement_page.dart';
import '../../features/abonnement/presentation/paywall_page.dart';
import '../../features/annonces/presentation/annonce_page.dart';
import '../../features/compte/presentation/compte_page.dart';
import '../../features/brocante/presentation/brocante_page.dart';
import '../../features/calcul/presentation/calcul_page.dart';
import '../../features/dashboard/presentation/calendrier_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/depenses/presentation/depenses_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/plateformes/presentation/plateformes_page.dart';
import '../../features/reglages/presentation/reglages_page.dart';
import '../../features/stock/presentation/article_form_page.dart';
import '../../features/stock/presentation/etiquettes_page.dart';
import '../../features/stock/presentation/lot_form_page.dart';
import '../../features/stock/presentation/stock_page.dart';
import '../../features/activite/presentation/activite_page.dart';
import '../../features/aide/domain/contenu_aide.dart';
import '../../features/aide/presentation/aide_page.dart';
import '../../features/aide/presentation/page_legale_page.dart';
import '../../features/dashboard/presentation/bilan_annuel_page.dart';
import '../../features/ventes/presentation/recu_page.dart';
import '../../features/ventes/presentation/ventes_page.dart';
import '../../features/terrain/presentation/inventaire_page.dart';
import '../../features/terrain/presentation/recherche_globale_page.dart';
import '../../features/partage/presentation/carte_bilan_page.dart';
import '../../features/partage/presentation/import_ventes_page.dart';
import '../../features/partage/presentation/rapport_pdf_page.dart';
import '../../features/stock/presentation/plan_baisses_page.dart';
import '../../features/caisse/presentation/caisse_page.dart';
import '../../features/contacts/presentation/contacts_page.dart';
import '../../features/promotions/presentation/campagnes_page.dart';
import '../../features/accomplissements/presentation/nouveautes_page.dart';
import '../../features/accomplissements/presentation/trophees_page.dart';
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
      GoRoute(
        path: '/abonnement/gerer',
        name: 'abonnement-gerer',
        builder: (context, state) => const GestionAbonnementPage(),
      ),
      GoRoute(
        path: '/plateformes',
        name: 'plateformes',
        pageBuilder: (context, state) =>
            _pageDouce(state, const PlateformesPage()),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        pageBuilder: (context, state) =>
            _pageDouce(state, const NotificationsPage()),
      ),
      GoRoute(
        path: '/presentation',
        name: 'presentation',
        pageBuilder: (context, state) => _pageDouce(
          state,
          OnboardingPage(onTermine: () => context.go('/reglages')),
        ),
      ),
      GoRoute(
        path: '/etiquettes',
        name: 'etiquettes',
        pageBuilder: (context, state) =>
            _pageDouce(state, const EtiquettesPage()),
      ),
      GoRoute(
        path: '/calendrier',
        name: 'calendrier',
        pageBuilder: (context, state) =>
            _pageDouce(state, const CalendrierPage()),
      ),
      GoRoute(
        path: '/activite',
        name: 'activite',
        pageBuilder: (context, state) =>
            _pageDouce(state, const ActivitePage()),
      ),
      GoRoute(
        path: '/depenses',
        name: 'depenses',
        pageBuilder: (context, state) =>
            _pageDouce(state, const DepensesPage()),
      ),
      GoRoute(
        path: '/aide',
        name: 'aide',
        pageBuilder: (context, state) => _pageDouce(state, const AidePage()),
      ),
      GoRoute(
        path: '/cgu',
        name: 'cgu',
        pageBuilder: (context, state) =>
            _pageDouce(state, const PageLegalePage(page: pageCgu)),
      ),
      GoRoute(
        path: '/confidentialite',
        name: 'confidentialite',
        pageBuilder: (context, state) =>
            _pageDouce(state, const PageLegalePage(page: pageConfidentialite)),
      ),
      GoRoute(
        path: '/bilan-annuel',
        name: 'bilan-annuel',
        pageBuilder: (context, state) =>
            _pageDouce(state, const BilanAnnuelPage()),
      ),
      GoRoute(
        path: '/inventaire',
        name: 'inventaire',
        pageBuilder: (context, state) =>
            _pageDouce(state, const InventairePage()),
      ),
      GoRoute(
        path: '/recherche',
        name: 'recherche',
        pageBuilder: (context, state) =>
            _pageDouce(state, const RechercheGlobalePage()),
      ),
      GoRoute(
        path: '/import-ventes',
        name: 'import-ventes',
        pageBuilder: (context, state) =>
            _pageDouce(state, const ImportVentesPage()),
      ),
      GoRoute(
        path: '/carte-bilan',
        name: 'carte-bilan',
        pageBuilder: (context, state) =>
            _pageDouce(state, const CarteBilanPage()),
      ),
      GoRoute(
        path: '/rapport-pdf',
        name: 'rapport-pdf',
        pageBuilder: (context, state) =>
            _pageDouce(state, const RapportPdfPage()),
      ),
      GoRoute(
        path: '/plan-baisses',
        name: 'plan-baisses',
        pageBuilder: (context, state) =>
            _pageDouce(state, const PlanBaissesPage()),
      ),
      GoRoute(
        path: '/caisse',
        name: 'caisse',
        pageBuilder: (context, state) => _pageDouce(state, const CaissePage()),
      ),
      GoRoute(
        path: '/contacts',
        name: 'contacts',
        pageBuilder: (context, state) =>
            _pageDouce(state, const ContactsPage()),
      ),
      GoRoute(
        path: '/soldes',
        name: 'soldes',
        pageBuilder: (context, state) => _pageDouce(
          state,
          CampagnesPage(
            articlesPreselectionnes: {
              for (final brut
                  in (state.uri.queryParameters['articles'] ?? '').split(','))
                if (int.tryParse(brut.trim()) != null) int.parse(brut.trim()),
            },
          ),
        ),
      ),
      GoRoute(
        path: '/trophees',
        name: 'trophees',
        pageBuilder: (context, state) =>
            _pageDouce(state, const TropheesPage()),
      ),
      GoRoute(
        path: '/nouveautes',
        name: 'nouveautes',
        pageBuilder: (context, state) =>
            _pageDouce(state, const NouveautesPage()),
      ),
      GoRoute(
        path: '/compte',
        name: 'compte',
        builder: (context, state) => const ComptePage(),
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
                    builder: (context, state) =>
                        ArticleFormPage(prefill: state.uri.queryParameters),
                  ),
                  GoRoute(
                    path: 'lot',
                    name: 'stock-lot',
                    builder: (context, state) => const LotFormPage(),
                  ),
                  GoRoute(
                    path: ':id/annonce',
                    name: 'stock-annonce',
                    builder: (context, state) => AnnoncePage(
                      articleId: int.parse(state.pathParameters['id']!),
                    ),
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
                routes: [
                  GoRoute(
                    path: 'recu/:id',
                    name: 'ventes-recu',
                    builder: (context, state) => RecuPage(
                      venteId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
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
                // Pages de section : la barre de navigation reste visible
                // et le retour revient au hub.
                routes: [
                  for (final section in SectionReglages.values)
                    GoRoute(
                      path: section.name,
                      name: 'reglages-${section.name}',
                      pageBuilder: (context, state) => _pageDouce(
                        state,
                        ReglagesSectionPage(section: section),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Transition douce (fondu + léger glissement) pour les écrans V4.
CustomTransitionPage<void> _pageDouce(GoRouterState state, Widget page) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: page,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondary, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        ),
      );
    },
  );
}
