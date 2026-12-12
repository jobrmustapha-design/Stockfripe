import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';
import 'couleur_accent.dart';

/// Construit les thèmes clair et sombre de StockFripe à partir des tokens.
/// Style « design pro » (v2.0) : surfaces teintées bleu nuit, cartes à
/// ombre signature, champs remplis
/// arrondis, boutons pleins de 52 dp, navigation et dialogues soignés.
abstract final class AppTheme {
  AppTheme._();

  /// Thème clair, dans la nuance de bleu choisie (étape 16).
  static ThemeData clair([NuanceBleue nuance = NuanceBleue.royal]) =>
      _construire(Brightness.light, nuance);

  /// Thème sombre, dans la nuance de bleu choisie (étape 16).
  static ThemeData sombre([NuanceBleue nuance = NuanceBleue.royal]) =>
      _construire(Brightness.dark, nuance);

  static ThemeData _construire(Brightness luminosite, NuanceBleue nuance) {
    final sombre = luminosite == Brightness.dark;

    final scheme = ColorScheme(
      brightness: luminosite,
      primary: nuance.primaire(sombre),
      onPrimary: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      secondary: sombre ? AppTokens.limeAccent : AppTokens.emeraude,
      onSecondary: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      tertiary: AppTokens.dorePremium,
      onTertiary: AppTokens.foretProfond,
      error: sombre ? AppTokens.rougeClair : AppTokens.rougeErreur,
      onError: sombre ? AppTokens.encreSurMarqueSombre : Colors.white,
      surface: sombre ? AppTokens.surfaceSombre : Colors.white,
      onSurface: sombre ? AppTokens.encreSombre : AppTokens.encreClaire,
      surfaceContainerLowest: sombre ? AppTokens.nuitProfonde : Colors.white,
      surfaceContainerLow: sombre
          ? const Color(0xFF0A1830)
          : const Color(0xFFF7FAFE),
      surfaceContainer: sombre
          ? AppTokens.surfaceSombre
          : const Color(0xFFEFF4FC),
      surfaceContainerHigh: sombre
          ? AppTokens.surfaceNuit
          : AppTokens.surfaceTeinteeClaire,
      surfaceContainerHighest: sombre
          ? const Color(0xFF16305E)
          : const Color(0xFFDCE9FB),
      onSurfaceVariant: sombre
          ? const Color(0xFFB9CBE8)
          : const Color(0xFF40536E),
      primaryContainer: nuance.pastille(sombre),
      onPrimaryContainer: sombre
          ? AppTokens.encreSombre
          : AppTokens.foretProfond,
      secondaryContainer: sombre
          ? const Color(0xFF0E2C4A)
          : const Color(0xFFD8F4FC),
      onSecondaryContainer: sombre
          ? const Color(0xFFC9F2FD)
          : const Color(0xFF064E63),
      tertiaryContainer: sombre
          ? const Color(0xFF3A2E10)
          : const Color(0xFFF7EBC8),
      onTertiaryContainer: sombre
          ? const Color(0xFFF3DFAC)
          : const Color(0xFF57430A),
      outline: sombre ? const Color(0xFF33507E) : const Color(0xFFB9CCE6),
      outlineVariant: sombre
          ? const Color(0xFF1D3560)
          : const Color(0xFFD9E5F5),
      inverseSurface: sombre ? AppTokens.creme : AppTokens.foretProfond,
      onInverseSurface: sombre ? AppTokens.encreClaire : AppTokens.creme,
      shadow: AppTokens.nuitProfonde,
      scrim: AppTokens.nuitProfonde,
    );

    const chiffres = [FontFeature.tabularFigures()];
    final texteBase =
        TextTheme(
          displaySmall: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.1,
            fontFeatures: chiffres,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.15,
            fontFeatures: chiffres,
          ),
          labelSmall: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
          labelMedium: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          bodySmall: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.texteS,
            height: 1.45,
            letterSpacing: 0.2,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.texteM,
            height: 1.45,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.texteL,
            height: 1.5,
          ),
          labelLarge: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.texteL,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          titleSmall: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.titreS,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleMedium: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.titreM,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
          headlineSmall: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.titreL,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            fontFeatures: chiffres,
            color: scheme.onSurface,
          ),
        ).apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
          fontFamily: 'Roboto',
        );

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
      // Typographie explicite : Roboto (police système Android, libre),
      // chiffres tabulaires sur les montants via le TextTheme.
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: sombre
          ? AppTokens.fondSombre
          : AppTokens.fondClair,
      textTheme: texteBase,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: sombre ? AppTokens.fondSombre : AppTokens.fondClair,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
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
        labelStyle: TextStyle(
          fontFamily: 'Roboto',
          color: scheme.onSurface.withValues(alpha: 0.75),
        ),
        hintStyle: TextStyle(
          fontFamily: 'Roboto',
          color: scheme.onSurface.withValues(alpha: 0.5),
        ),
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
          textStyle: TextStyle(
            fontFamily: 'Roboto',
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
          textStyle: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonXl),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        backgroundColor: scheme.surface,
        selectedColor: nuance.pastille(sombre),
        checkmarkColor: scheme.primary,
        labelStyle: TextStyle(
          fontFamily: 'Roboto',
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
        extendedTextStyle: TextStyle(
          fontFamily: 'Roboto',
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
          fontFamily: 'Roboto',
          fontSize: AppTokens.titreS,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: sombre ? AppTokens.creme : AppTokens.foretProfond,
        contentTextStyle: TextStyle(
          fontFamily: 'Roboto',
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
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.rayonXl),
          ),
        ),
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(44, 5),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rayonM),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        textStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: AppTokens.texteM,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.onSurfaceVariant,
          selectedBackgroundColor: nuance.pastille(sombre),
          selectedForegroundColor: scheme.primary,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: AppTokens.texteM,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        side: BorderSide(color: scheme.outline, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppTokens.cyanElectrique,
        textColor: AppTokens.nuitProfonde,
        textStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppTokens.rayonS),
        ),
        textStyle: TextStyle(
          fontFamily: 'Roboto',
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: scheme.primary,
        collapsedIconColor: scheme.onSurfaceVariant,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        dividerColor: scheme.outlineVariant,
        labelStyle: TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w700,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: 0.35),
        ),
        radius: const Radius.circular(99),
        thickness: const WidgetStatePropertyAll(4),
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppTokens.foretProfond.withValues(alpha: 0.12),
        // Pastille et icône de l'onglet actif : contraste ≥ 4,5 dans les
        // deux thèmes (vérifié par test).
        indicatorColor: nuance.pastille(sombre),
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
            fontFamily: 'Roboto',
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
