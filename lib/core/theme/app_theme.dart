import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Construit les thèmes clair et sombre de StockFripe à partir des tokens.
/// Style « version pro » : cartes bordées à ombre douce, champs remplis
/// arrondis, boutons pleins de 52 dp, navigation et dialogues soignés.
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
      secondary: sombre ? AppTokens.limeAccent : AppTokens.emeraude,
      onSecondary:
          sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      tertiary: AppTokens.dorePremium,
      onTertiary: AppTokens.foretProfond,
      error: sombre ? AppTokens.rougeClair : AppTokens.rougeErreur,
      onError: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      surface: sombre ? AppTokens.surfaceSombre : Colors.white,
      onSurface: sombre ? AppTokens.encreSombre : AppTokens.encreClaire,
      surfaceContainerHighest:
          sombre ? const Color(0xFF16302A) : const Color(0xFFEAF1EA),
      outline:
          sombre ? const Color(0xFF2A4A3E) : const Color(0xFFD7E2D7),
      outlineVariant:
          sombre ? const Color(0xFF1E3A30) : const Color(0xFFE3ECE3),
    );

    final texteBase = TextTheme(
      bodySmall: const TextStyle(
        fontSize: AppTokens.texteS,
        height: 1.45,
        letterSpacing: 0.2,
      ),
      bodyMedium: const TextStyle(
        fontSize: AppTokens.texteM,
        height: 1.45,
      ),
      bodyLarge: const TextStyle(
        fontSize: AppTokens.texteL,
        height: 1.5,
      ),
      labelLarge: const TextStyle(
        fontSize: AppTokens.texteL,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      titleSmall: const TextStyle(
        fontSize: AppTokens.titreS,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: const TextStyle(
        fontSize: AppTokens.titreM,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      headlineSmall: TextStyle(
        fontSize: AppTokens.titreL,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: scheme.onSurface,
      ),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final bordureChamp = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.rayonM),
      borderSide: BorderSide(color: scheme.outline),
    );

    final formeBouton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.rayonM),
    );
    const tailleBouton = Size(0, AppTokens.hauteurBouton);
    const margeBouton = EdgeInsets.symmetric(
      horizontal: AppTokens.espaceL,
      vertical: AppTokens.espaceM,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          sombre ? AppTokens.fondSombre : AppTokens.fondClair,
      textTheme: texteBase,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor:
            sombre ? AppTokens.fondSombre : AppTokens.fondClair,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: AppTokens.titreM,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: bordureChamp,
        enabledBorder: bordureChamp,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
          borderSide: BorderSide(color: scheme.error),
        ),
        labelStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.75)),
        hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.5)),
        prefixIconColor: scheme.primary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.espaceM,
          vertical: AppTokens.espaceM,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: sombre ? 0 : 1,
        shadowColor: AppTokens.foretProfond.withValues(alpha: 0.10),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonL),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: tailleBouton,
          padding: margeBouton,
          shape: formeBouton,
          textStyle: const TextStyle(
            fontSize: AppTokens.texteL,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: tailleBouton,
          padding: margeBouton,
          shape: formeBouton,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: tailleBouton,
          padding: margeBouton,
          shape: formeBouton,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppTokens.cibleTactileMin),
          shape: formeBouton,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonXl),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        backgroundColor: scheme.surface,
        selectedColor: sombre
            ? AppTokens.pastilleOngletActifSombre
            : AppTokens.pastilleOngletActifClair,
        checkmarkColor: scheme.primary,
        labelStyle: TextStyle(
          fontSize: AppTokens.texteM,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.espaceM,
          vertical: AppTokens.espaceS,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonL),
        ),
        extendedTextStyle: const TextStyle(
          fontSize: AppTokens.texteL,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonXl),
        ),
        titleTextStyle: TextStyle(
          fontSize: AppTokens.titreS,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: sombre ? AppTokens.creme : AppTokens.foretProfond,
        contentTextStyle: TextStyle(
          color: sombre ? AppTokens.encreClaire : AppTokens.creme,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
        ),
        insetPadding: const EdgeInsets.all(AppTokens.espaceM),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonL),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.espaceM,
          vertical: AppTokens.espaceXs,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppTokens.foretProfond.withValues(alpha: 0.12),
        // Pastille et icône de l'onglet actif : contraste ≥ 4,5 dans les
        // deux thèmes (vérifié par test).
        indicatorColor: sombre
            ? AppTokens.pastilleOngletActifSombre
            : AppTokens.pastilleOngletActifClair,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonXl),
        ),
        iconTheme: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return IconThemeData(
            size: 26,
            color: actif
                ? scheme.primary
                : scheme.onSurface.withValues(alpha: 0.65),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return TextStyle(
            fontSize: AppTokens.texteS,
            fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
            color: actif
                ? scheme.primary
                : scheme.onSurface.withValues(alpha: 0.65),
          );
        }),
      ),
    );
  }
}
