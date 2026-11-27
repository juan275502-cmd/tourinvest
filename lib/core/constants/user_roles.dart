/// Roles de usuario soportados por TourInvest.
///
/// El rol viaja en la respuesta del login (`LoginResponse.rol`) y se persiste
/// junto a la sesión. Los valores son exactamente los del enum Java
/// `Rol.NombreRol` (`Administrador`, `Analista`, `Inversionista`), que es la
/// fuente canónica del contrato.
class UserRole {
  UserRole._();

  static const String admin = 'Administrador';
  static const String analyst = 'Analista';
  static const String investor = 'Inversionista';

  /// Rol del super-usuario local: puede ver los 3 roles en un panel único.
  static const String superUser = 'SuperUsuario';

  /// Normaliza un rol recibido de la API al valor canónico.
  ///
  /// Se tolera que llegue en mayúsculas (`ADMINISTRADOR`) para no romper
  /// sesiones guardadas antes del ajuste de contrato; cualquier valor
  /// desconocido se devuelve tal cual (y luego no casa con ningún rol).
  static String? normalize(String? rol) {
    if (rol == null) return null;
    final limpio = rol.trim();
    if (limpio.isEmpty) return null;
    switch (limpio.toLowerCase()) {
      case 'administrador':
        return admin;
      case 'analista':
        return analyst;
      case 'inversionista':
        return investor;
      case 'superusuario':
        return superUser;
      default:
        return limpio;
    }
  }

  /// Compara un rol recibido contra un rol canónico, tolerando diferencias
  /// de mayúsculas/espacios. Es la única forma admitida de comparar roles.
  static bool matches(String? rol, String canonical) =>
      normalize(rol) == canonical;

  /// Indica si el rol corresponde a un administrador.
  static bool isAdmin(String? rol) => matches(rol, admin);

  /// Indica si el rol corresponde a un analista.
  static bool isAnalyst(String? rol) => matches(rol, analyst);

  /// Indica si el rol corresponde a un inversionista.
  static bool isInvestor(String? rol) => matches(rol, investor);

  /// Indica si el rol corresponde al super-usuario local.
  static bool isSuperUser(String? rol) => matches(rol, superUser);
}
