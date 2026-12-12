import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/widgets/ecran_demarrage.dart';
import 'core/theme/app_theme.dart';
import 'features/compte/application/sauvegarde_auto_provider.dart';
import 'features/onboarding/presentation/onboarding_page.dart';
import 'features/reglages/application/couleur_accent_provider.dart';
import 'features/reglages/application/taille_texte_provider.dart';
import 'features/reglages/domain/taille_texte.dart';
import 'features/reglages/application/theme_prefs_provider.dart';

/// Application racine : thème clair/sombre et navigation par onglets.
class StockFripeApp extends ConsumerStatefulWidget {
  const StockFripeApp({super.key});

  @override
  ConsumerState<StockFripeApp> createState() => _StockFripeAppState();
}

class _StockFripeAppState extends ConsumerState<StockFripeApp> {
  @override
  void initState() {
    super.initState();
    // Sauvegarde protégée (V8) : copie automatique locale datée,
    // régénérée au plus 1 fois par jour si des données existent.
    // Silencieuse, jamais bloquante pour l'ouverture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sauvegardeProtegeeProvider.notifier).assurerSauvegardeAuto();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final modeTheme = ref.watch(themeModeProvider);
    final nuance = ref.watch(couleurAccentProvider);
    final tailleTexte = ref.watch(tailleTexteProvider);

    return MaterialApp.router(
      title: 'StockFripe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair(nuance),
      darkTheme: AppTheme.sombre(nuance),
      themeMode: modeTheme,
      routerConfig: router,
      builder: (context, child) {
        // Accessibilité (V10) : taille du texte choisie, bornée.
        final media = MediaQuery.of(context);
        final facteurSysteme = media.textScaler.scale(1);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              facteurTexteBorne(
                facteurSysteme: facteurSysteme,
                taille: tailleTexte,
              ),
            ),
          ),
          child: EcranDemarrage(
            child: OnboardingGate(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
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
