import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

import '../domain/abonnement.dart';
import 'revenuecat_service_abonnement.dart';
import 'service_abonnement_indisponible.dart';

/// Choisit le service d'abonnement au démarrage.
///
/// - Clé RevenueCat fournie (iOS / Android) → vrais achats.
/// - Application publiée sur mobile SANS clé → [ServiceAbonnementIndisponible]
///   (jamais de Premium gratuit par oubli de configuration), sauf si la
///   compilation passe `--dart-define=ABONNEMENT_SIMULE=true`.
/// - Sinon (développement, tests, démo web) → `null` : le fournisseur par
///   défaut (le faux service) reste actif.
Future<ServiceAbonnement?> choisirServiceAbonnement() async {
  try {
    final reel = await RevenueCatServiceAbonnement.creerSiConfigure();
    if (reel != null) return reel;
  } catch (_) {
    // Échec de configuration : on retombe sur la règle ci-dessous.
  }
  const simule = bool.fromEnvironment('ABONNEMENT_SIMULE');
  if (kReleaseMode && !kIsWeb && !simule) {
    return const ServiceAbonnementIndisponible();
  }
  return null;
}
