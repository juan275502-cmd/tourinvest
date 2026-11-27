// DTO de solicitud de inicio de sesión.
import 'package:tourinvest/features/authentication/domain/entities/user.dart';

class LoginRequest {
  const LoginRequest({required this.correo, required this.password});

  final String correo;
  final String password;

  Map<String, dynamic> toJson() => {'correo': correo, 'contrasena': password};
}

/// DTO de respuesta de inicio de sesión (contrato: {token, nombre1, correo, rol}).
class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.nombre1,
    required this.correo,
    required this.rol,
  });

  final String token;
  final String nombre1;
  final String correo;
  final String rol;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    token: json['token'] as String,
    nombre1: json['nombre1'] as String,
    correo: json['correo'] as String,
    rol: json['rol'] as String,
  );

  /// Convierte a la entidad de dominio.
  User toEntity() {
    return User(
      id: correo,
      nombre1: nombre1,
      correo: correo,
      rol: rol,
      token: token,
    );
  }
}
