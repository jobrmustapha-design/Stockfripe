import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Construit les thèmes clair et sombre de StockFripe à partir des tokens.
abstract final class AppTheme {
  AppTheme._();

  /// Thème clair.
  static ThemeData clair() => _construire(Brightness.light);

  /// Thème sombre.
  static ThemeData sombre() => _construire(Brightness.dark);

  static ThemeData _construire(Brightness luminosite) {
    final sombre = luminosite == Brightness.dark;

    final scheme = ColorScheme(
      brightness: luminosite,
      primary: sombre ? AppTokens.vertMarqueClair : AppTokens.vertMarque,
      onPrimary: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      secondary: sombre ? AppTokens.vertMarqueClair : AppTokens.vertMarque,
      onSecondary: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      error: sombre ? const Color(0xFFF87171) : AppTokens.rougeErreur,
      onError: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      surface: sombre ? const Color(0xFF1E293B) : Colors.white,
      onSurface: sombre ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
    );

    final texteBase = const TextTheme(
      bodySmall: TextStyle(fontSize: AppTokens.texteS),
      bodyMedium: TextStyle(fontSize: AppTokens.texteM),
      bodyLarge: TextStyle(fontSize: AppTokens.texteL),
      titleSmall: TextStyle(
        fontSize: AppTokens.titreS,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        fontSize: AppTokens.titreM,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: TextStyle(
        fontSize: AppTokens.titreL,
        fontWeight: FontWeight.w700,
      ),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          sombre ? AppTokens.fondSombre : AppTokens.fondClair,
      textTheme: texteBase,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
        ),
        contentPadding: const EdgeInsets.all(AppTokens.espaceM),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        // Pastille et icône de l'onglet actif : contraste ≥ 4,5 dans les
        // deux thèmes (vérifié par test).
        indicatorColor: sombre
            ? AppTokens.pastilleOngletActifSombre
            : AppTokens.pastilleOngletActifClair,
        iconTheme: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return IconThemeData(
            color: actif
                ? scheme.primary
                : scheme.onSurface.withValues(alpha: 0.7),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return TextStyle(
            fontSize: AppTokens.texteS,
            fontWeight: actif ? FontWeight.w600 : FontWeight.w400,
            color: actif
                ? scheme.primary
                : scheme.onSurface.withValues(alpha: 0.7),
          );
        }),
      ),
    );
  }
}
