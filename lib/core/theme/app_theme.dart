import 'package:material_ui/material_ui.dart';

/// Tema visual centralizado de TourInvest.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.success,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: Color(0xFF17212B),
      onSurfaceVariant: Color(0xFF526171),
      outline: Color(0xFF8996A3),
      outlineVariant: Color(0xFFD5DDE5),
      surfaceContainerHighest: Color(0xFFF0F3F6),
    );

    return _baseTheme(
      scheme: scheme,
      scaffold: const Color(0xFFF2F4F7),
      card: Colors.white,
      field: const Color(0xFFF8FAFC),
      appBar: Colors.white,
      appBarForeground: AppColors.primary,
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: Color(0xFF8DB9E5),
      onPrimary: Color(0xFF10243A),
      secondary: Color(0xFF72D6A0),
      onSecondary: Color(0xFF092719),
      error: Color(0xFFFF8A80),
      onError: Color(0xFF410002),
      surface: Color(0xFF172432),
      onSurface: Color(0xFFF1F5F9),
      onSurfaceVariant: Color(0xFFD0DBE5),
      outline: Color(0xFF9BAFC1),
      outlineVariant: Color(0xFF526779),
      surfaceContainerHighest: Color(0xFF263747),
    );

    return _baseTheme(
      scheme: scheme,
      scaffold: const Color(0xFF0B1219),
      card: const Color(0xFF172432),
      field: const Color(0xFF132333),
      appBar: const Color(0xFF172432),
      appBarForeground: const Color(0xFFF1F5F9),
    );
  }

  static ThemeData _baseTheme({
    required ColorScheme scheme,
    required Color scaffold,
    required Color card,
    required Color field,
    required Color appBar,
    required Color appBarForeground,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final textColor = scheme.onSurface;
    final secondaryText = scheme.onSurfaceVariant;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scaffold,
      canvasColor: scaffold,
      cardTheme: CardThemeData(
        color: card,
        elevation: isDark ? 0 : 2,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .65)),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: appBar,
        foregroundColor: appBarForeground,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: appBarForeground,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        labelStyle: TextStyle(color: secondaryText),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(color: secondaryText.withValues(alpha: .95)),
        prefixIconColor: secondaryText,
        suffixIconColor: secondaryText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark
              ? const Color(0xFF267A50)
              : const Color(0xFF247A4B),
          foregroundColor: Colors.white,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          disabledForegroundColor: secondaryText,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: secondaryText,
        textColor: textColor,
        selectedColor: scheme.primary,
        selectedTileColor: scheme.primary.withValues(alpha: .10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(scheme.surfaceContainerHighest),
        headingRowHeight: 52,
        dataRowMinHeight: 48,
        dataRowMaxHeight: 64,
        horizontalMargin: 18,
        columnSpacing: 24,
        headingTextStyle: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        dataTextStyle: TextStyle(color: textColor, fontSize: 13),
        dividerThickness: 1,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: textColor, fontSize: 14),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
      ),
      iconTheme: IconThemeData(color: secondaryText),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: isDark ? 0 : 3,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF263747)
            : const Color(0xFF17212B),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF31475A) : const Color(0xFF17212B),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primary.withValues(alpha: .16),
        secondarySelectedColor: scheme.secondary.withValues(alpha: .16),
        labelStyle: TextStyle(color: textColor, fontSize: 13),
        secondaryLabelStyle: TextStyle(color: textColor, fontSize: 13),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : secondaryText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: secondaryText,
        indicatorColor: scheme.primary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      dividerColor: scheme.outlineVariant,
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          scheme.outline.withValues(alpha: .55),
        ),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(7),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: textColor,
          fontSize: 30,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: textColor,
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: TextStyle(
          color: textColor,
          fontSize: 23,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: textColor,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: textColor, fontSize: 16),
        bodyMedium: TextStyle(color: secondaryText, fontSize: 14),
        bodySmall: TextStyle(color: secondaryText, fontSize: 12),
        labelLarge: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(color: secondaryText, fontSize: 12),
      ),
    );
  }
}

/// Paleta base de TourInvest.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1E3A5F);
  static const Color primaryHover = Color(0xFF14263E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color verde = Color(0xFF2E8B57);
  static const Color success = Color(0xFF247A4B);
  static const Color successHover = Color(0xFF1D633D);
  static const Color background = Color(0xFFF2F4F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF17212B);
  static const Color onSurfaceVariant = Color(0xFF526171);
  static const Color error = Color(0xFFC0392B);
  static const Color errorHover = Color(0xFF931F17);
  static const Color warning = Color(0xFFC09A3A);
  static const Color accent = Color(0xFFC09A3A);
  static const Color textoSecundario = Color(0xFF526171);
  static const Color outline = Color(0xFF1E3A5F);
  static const Color avatar = Color(0xFF2E8B57);
  static const Color box = Color.fromRGBO(0, 0, 0, 0.25);
  static const Color border = Color.fromRGBO(28, 43, 28, 0.12);
}
