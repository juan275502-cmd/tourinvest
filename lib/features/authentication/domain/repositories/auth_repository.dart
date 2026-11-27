import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';

/// Contrato del repositorio de autenticación.
///
/// Implementado por la capa de datos ([AuthRepositoryImpl]). El dominio solo
/// conoce esta abstracción.
abstract class AuthRepository {
  /// Inicia sesión con correo y contraseña.
  Future<Either<Failure, User>> login(String email, String password);

  /// Inicia sesión con Google.
  Future<Either<Failure, User>> loginWithGoogle();

  /// Registra un nuevo usuario. El backend no devuelve token (no inicia sesión).
  Future<Either<Failure, void>> register({
    required String nombre1,
    required String apellido1,
    required String cedula,
    required String email,
    required String fechaNacimiento,
    required String password,
    required String confirmPassword,
  });

  /// Solicita recuperación de contraseña por correo.
  Future<Either<Failure, String>> recoverPassword(String email);

  /// Cierra la sesión y elimina el token almacenado.
  Future<Either<Failure, void>> logout();

  /// Usuario en sesión actual (null si no hay sesión).
  User? get currentUser;

  /// Indica si hay una sesión activa.
  bool get isAuthenticated;
}
