import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Mode de thème de l'application.
///
/// Un paramètre d'URL `?theme=clair` ou `?theme=sombre` force le thème
/// (utilisé pour les captures d'écran et la QA). Sans paramètre, le thème
/// suit la préférence du système.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final parametre = Uri.base.queryParameters['theme'];
  return switch (parametre) {
    'clair' => ThemeMode.light,
    'sombre' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// Application racine : thème clair/sombre et navigation par onglets.
class StockFripeApp extends ConsumerWidget {
  const StockFripeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final modeTheme = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'StockFripe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair(),
      darkTheme: AppTheme.sombre(),
      themeMode: modeTheme,
      routerConfig: router,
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
