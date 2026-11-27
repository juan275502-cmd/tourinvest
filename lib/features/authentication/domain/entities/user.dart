import 'package:tourinvest/core/constants/user_roles.dart';

/// Entidad de dominio que representa a un usuario autenticado de TourInvest.
///
/// No depende de Flutter ni de la capa de datos. Es el contrato que usan los
/// casos de uso y la presentación.
class User {
  const User({
    required this.id,
    required this.nombre1,
    required this.correo,
    required this.rol,
    this.token,
    this.isLocal = false,
    this.canVerifyRoles = false,
  });

  final String id;
  final String nombre1;
  final String correo;
  final String rol;
  final String? token;

  /// Indica si la sesión fue creada por el usuario local (sin conexión).
  /// Cuando es `true`, las peticiones al backend no se realizarán porque
  /// no habrá token JWT válido.
  final bool isLocal;
  final bool canVerifyRoles;

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  bool get isAdmin => UserRole.isAdmin(rol);
  bool get isAnalyst => UserRole.isAnalyst(rol);
  bool get isInvestor => UserRole.isInvestor(rol);

  /// Indica si el rol corresponde al super-usuario local.
  bool get isSuperUser => UserRole.isSuperUser(rol);

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    nombre1: json['nombre1'] as String,
    correo: json['correo'] as String,
    rol: json['rol'] as String,
    token: json['token'] as String?,
    isLocal: json['isLocal'] as bool? ?? false,
    canVerifyRoles: json['canVerifyRoles'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre1': nombre1,
    'correo': correo,
    'rol': rol,
    'token': token,
    'isLocal': isLocal,
    'canVerifyRoles': canVerifyRoles,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
