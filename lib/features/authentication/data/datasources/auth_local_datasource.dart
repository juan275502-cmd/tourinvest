import 'package:tourinvest/core/constants/local_auth_constants.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/features/authentication/data/models/login_model.dart';

/// Origen de datos local (sin conexión) para el usuario local.
///
/// No realiza peticiones HTTP. Valida las credenciales contra un
/// super-usuario integrado en la app y devuelve una [LoginResponse]
/// cuando coinciden. Se usa como respaldo cuando el backend no responde.
abstract class AuthLocalDatasource {
  /// Credenciales del usuario local.
  String get email;

  /// Valida las credenciales localmente. Lanza [Exception] si no coinciden.
  LoginResponse authenticate(String email, String password);
}

class AuthLocalDatasourceImpl implements AuthLocalDatasource {
  @override
  String get email => LocalAuthConstants.localEmail;

  @override
  LoginResponse authenticate(String email, String password) {
    final correoOk = email.trim() == LocalAuthConstants.localEmail;
    final passOk = password == LocalAuthConstants.localPassword;

    if (!correoOk || !passOk) {
      throw Exception('Credenciales locales inválidas');
    }

    return LoginResponse(
      token: LocalAuthConstants.localToken,
      nombre1: LocalAuthConstants.localName,
      correo: LocalAuthConstants.localEmail,
      rol: UserRole.superUser,
    );
  }
}
