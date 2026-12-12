import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../brocante/application/session_brocante_provider.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../reglages/application/theme_prefs_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../../terrain/application/terrain_providers.dart';
import '../../terrain/domain/inventaire.dart';
import '../domain/nouveautes.dart';
import '../domain/trophees.dart';

/// Trophées calculés depuis les données réelles du moment
/// (étape 28, V18) : aucun état stocké, aucun faux déblocage.
final tropheesProvider = Provider<List<Trophee>>((ref) {
  final articles = ref.watch(tousArticlesProvider).value ?? const [];
  final ventes = ref.watch(ventesProvider).value ?? const [];
  final sessionInventaire = ref.watch(sessionInventaireProvider);
  final progression = progressionInventaire(sessionInventaire, articles);
  return calculerTrophees(
    articles: articles,
    ventes: ventes,
    campagnesCreees: ref.watch(campagnesSoldesProvider).length,
    objectifMensuel: ref.watch(objectifMensuelProvider),
    sessionBrocanteAvecAchats:
        (ref.watch(sessionBrocanteProvider)?.achats.isNotEmpty ?? false),
    inventaireSansEcart:
        sessionInventaire.terminee &&
        progression.total > 0 &&
        progression.trouves == progression.total,
  );
});

/// Badge « Nouveautés » : vrai tant que l'écran des nouveautés de
/// la version actuelle n'a pas été ouvert. Jamais bloquant.
class BadgeNouveautesNotifier extends Notifier<bool> {
  @override
  bool build() {
    try {
      return doitAfficherBadgeNouveautes(
        ref.read(sharedPrefsProvider).getString(cleVersionNouveautesVue),
      );
    } catch (_) {
      // Pas de stockage (tests) : pas de badge.
      return false;
    }
  }

  /// Marque les nouveautés de la version actuelle comme vues.
  Future<void> marquerVues() async {
    if (!state) return;
    state = false;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleVersionNouveautesVue, versionActuelle);
    } catch (_) {
      // En mémoire seulement.
    }
  }
}

final badgeNouveautesProvider = NotifierProvider<BadgeNouveautesNotifier, bool>(
  BadgeNouveautesNotifier.new,
);
