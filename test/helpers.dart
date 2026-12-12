import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/core/data/providers.dart';
import 'package:stockfripe/features/onboarding/domain/onboarding.dart';
import 'package:stockfripe/features/reglages/application/theme_prefs_provider.dart';

/// Base Drift en mémoire pour les tests (rien ne touche le disque).
BaseDeDonnees baseEnMemoire() =>
    BaseDeDonnees.pourTests(NativeDatabase.memory());

/// Surcharges de providers pour les tests : base en mémoire.
// ignore: strict_top_level_inference (le type Override n'est pas exporté)
surchargesTest(BaseDeDonnees base) => [
      baseDeDonneesProvider.overrideWithValue(base),
    ];

/// Surcharges avec SharedPreferences simulées (tests abonnement/thème).
// ignore: strict_top_level_inference (le type Override n'est pas exporté)
Future<dynamic> surchargesAvecPrefs(BaseDeDonnees base) async {
  // Présentation déjà vue : les tests widget ouvrent l'app directement.
  SharedPreferences.setMockInitialValues({cleOnboardingVu: true});
  final prefs = await SharedPreferences.getInstance();
  return [
    baseDeDonneesProvider.overrideWithValue(base),
    sharedPrefsProvider.overrideWithValue(prefs),
  ];
}
