import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/widgets/ecran_demarrage.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/onboarding_page.dart';
import 'features/reglages/application/couleur_accent_provider.dart';
import 'features/reglages/application/theme_prefs_provider.dart';

/// Application racine : thème clair/sombre et navigation par onglets.
class StockFripeApp extends ConsumerWidget {
  const StockFripeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final modeTheme = ref.watch(themeModeProvider);
    final nuance = ref.watch(couleurAccentProvider);

    return MaterialApp.router(
      title: 'StockFripe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair(nuance),
      darkTheme: AppTheme.sombre(nuance),
      themeMode: modeTheme,
      routerConfig: router,
      builder: (context, child) => EcranDemarrage(
        child: OnboardingGate(child: child ?? const SizedBox.shrink()),
      ),
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        cupertino.GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
