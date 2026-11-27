import 'package:material_ui/material_ui.dart';

/// Tema de la aplicación TourInvest (colores, tipografía, componentes).
///
/// Todos los colores provienen de [AppColors] para evitar valores hardcodeados
/// en los widgets.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.success,
        error: AppColors.error,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCFD6DD)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: AppColors.onSurface),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.textoSecundario),
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.success,
        error: AppColors.error,
        surface: const Color(0xFF16202B),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0B1219),
      cardTheme: CardThemeData(
        color: const Color(0xFF16202B),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Color(0xFF16202B),
        foregroundColor: Color(0xFFDCE6EE),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF16202B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3A4A5A)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFFDCE6EE),
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFC7D5E1)),
        bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF93A4B3)),
      ),
    );
  }
}

/// Paleta de colores de TourInvest (sin valores hardcodeados en UI).
class AppColors {
  AppColors._();

  // Paleta visual de TourInvest.
  static const Color primary = Color(0xFF1E3A5F); // azul oscuro
  static const Color primaryHover = Color(0xFF14263E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color verde = Color(0xFF2E8B57);
  static const Color success = Color(0xFF2E8B57);
  static const Color successHover = Color(0xFF256E46);
  static const Color background = Color(0xFFF2F4F7); // gris claro
  static const Color surface = Color(0xFFFFFFFF); // blanco / card
  static const Color onSurface = Color(0xFF1C2B1C);
  static const Color onSurfaceVariant = Color(0xFF1C2B1C);
  static const Color error = Color(0xFFC0392B);
  static const Color errorHover = Color(0xFF931F17);
  static const Color warning = Color(0xFFC09A3A);
  static const Color accent = Color(0xFFC09A3A);
  static const Color textoSecundario = Color(0xFF5A6B7B);
  static const Color outline = Color(0xFF1E3A5F);
  static const Color avatar = Color(0xFF2E8B57);
  static const Color box = Color.fromRGBO(0, 0, 0, 0.25);
  static const Color border = Color.fromRGBO(28, 43, 28, 0.12);
}
