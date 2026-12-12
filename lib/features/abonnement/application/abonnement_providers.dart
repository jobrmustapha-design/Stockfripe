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
