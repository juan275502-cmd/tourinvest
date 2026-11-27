/// Credenciales y constantes del usuario local (modo sin conexión).
///
/// El usuario local es un super-usuario integrado en la app que permite
/// iniciar sesión sin necesidad de conexión al backend. Se usa cuando:
///   - el dispositivo no tiene internet, o
///   - el backend no responde (timeout / connection error).
///
/// El rol asignado es [UserRole.superUser] (`'SuperUsuario'`), que le da
/// acceso a un panel unificado donde se visualizan los 3 roles
/// (Administrador, Analista e Inversionista) en pestañas separadas.
class LocalAuthConstants {
  LocalAuthConstants._();

  /// Correo del usuario local.
  static const String localEmail = 'local@tourinvest.com';

  /// Contraseña del usuario local.
  /// Cumple la política de contraseñas (mín 2 mayúsculas, 2 minúsculas,
  /// 2 números y 2 especiales) para reutilizarse en tests de validación.
  static const String localPassword = 'TourInvest2026!!';

  /// Nombre del usuario local.
  static const String localName = 'Usuario Local';

  /// Token sintético usado en sesiones locales (no es un JWT real).
  static const String localToken = 'local-session-token';
}
