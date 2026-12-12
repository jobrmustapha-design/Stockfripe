import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/onboarding.dart';

/// Afficher la présentation ? (première ouverture uniquement).
///
/// Sans SharedPreferences (certains tests) : faux, l'app s'ouvre
/// directement sur les écrans habituels.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    try {
      final dejaVu = ref.read(sharedPrefsProvider).getBool(cleOnboardingVu);
      return doitAfficherOnboarding(dejaVu: dejaVu, prefsDisponibles: true);
    } catch (_) {
      return doitAfficherOnboarding(dejaVu: null, prefsDisponibles: false);
    }
  }

  /// Marque la présentation comme vue et la ferme.
  Future<void> marquerVu() async {
    state = false;
    try {
      await ref.read(sharedPrefsProvider).setBool(cleOnboardingVu, true);
    } catch (_) {
      // Pas de stockage (tests) : fermé pour la session seulement.
    }
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
