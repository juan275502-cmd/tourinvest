import 'package:tourinvest/core/constants/user_roles.dart';

/// Tablas de navegación protegidas por rol.
class RoleNavigation {
  RoleNavigation._();

  /// Rutas públicas: accesibles sin sesión activa.
  static const Set<String> publicPaths = <String>{
    '/',
    '/login',
    '/registro',
    '/recuperar',
  };

  /// Prefijo de ruta protegida -> rol requerido.
  ///
  /// El prefijo (y no la ruta exacta) permite agrupar rutas con parámetros,
  /// por ejemplo `/empresas` y `/empresas/:id`.
  static const Map<String, String> protectedByPrefix = <String, String>{
    '/inversionista': UserRole.investor,
    '/empresas': UserRole.investor,
    '/analista': UserRole.analyst,
    '/admin': UserRole.admin,
  };

  /// Ruta de inicio (home) según el rol del usuario.
  ///
  /// Acepta el rol tal como venga de la API (mayúsculas/minúsculas) porque
  /// se normaliza antes de comparar.
  static String homeRouteForRole(String? rol, {bool canVerifyRoles = false}) {
    switch (UserRole.normalize(rol)) {
      case UserRole.admin:
        return '/admin';
      case UserRole.analyst:
        if (canVerifyRoles) return '/verificar-roles';
        return '/analista';
      case UserRole.investor:
        if (canVerifyRoles) return '/verificar-roles';
        return '/inversionista';
      default:
        return '/dashboard';
    }
  }

  /// Rol requerido para una ruta, o null si la ruta no está restringida.
  static String? requiredRoleFor(String location) {
    for (final entry in protectedByPrefix.entries) {
      if (location == entry.key || location.startsWith('${entry.key}/')) {
        return entry.value;
      }
    }
    return null;
  }

  /// Indica si la ruta requiere una sesión activa.
  static bool requiresAuth(String location) {
    return !publicPaths.contains(location);
  }
}
