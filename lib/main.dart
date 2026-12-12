import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/abonnement/application/abonnement_bootstrap.dart';
import 'features/abonnement/application/abonnement_providers.dart';
import 'features/reglages/application/theme_prefs_provider.dart';

/// Point d'entrée de StockFripe.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Vrais achats (RevenueCat) si une clé est fournie à la compilation.
  final abonnement = await choisirServiceAbonnement();
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        if (abonnement != null)
          serviceAbonnementProvider.overrideWithValue(abonnement),
      ],
      child: const StockFripeApp(),
    ),
  );
}
