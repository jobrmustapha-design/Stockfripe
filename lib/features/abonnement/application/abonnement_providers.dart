import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/abonnement.dart';
import 'faux_service_abonnement.dart';

/// Le service d'abonnement actif.
///
/// Point de bascule unique : remplacer le faux fournisseur par
/// l'implémentation RevenueCat ici quand le compte existera.
final serviceAbonnementProvider = Provider<ServiceAbonnement>((ref) {
  return FauxServiceAbonnement(ref.watch(sharedPrefsProvider));
});

/// État premium courant (flux).
final premiumProvider = StreamProvider<bool>((ref) {
  return ref.watch(serviceAbonnementProvider).observerPremium();
});

/// Vrai si l'utilisateur peut encore ajouter un article gratuitement.
bool peutAjouterArticle(bool premium, int articlesActifs) {
  return premium || articlesActifs < plafondArticlesGratuits;
}

/// Détails de l'abonnement en cours (plan, dates), si connus.
/// Recalculé à chaque changement d'état premium.
final detailsAbonnementProvider = FutureProvider<DetailsAbonnement?>((
  ref,
) async {
  ref.watch(premiumProvider);
  return ref.read(serviceAbonnementProvider).details();
});
