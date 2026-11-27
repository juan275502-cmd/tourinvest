import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';

/// Caso de uso: iniciar sesión.
class LoginUseCase {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, User>> call(String email, String password) =>
      _repository.login(email, password);
}

/// Caso de uso: registrar nuevo usuario.
class RegisterUseCase {
  RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call({
    required String nombre1,
    required String apellido1,
    required String cedula,
    required String email,
    required String fechaNacimiento,
    required String password,
    required String confirmPassword,
  }) => _repository.register(
    nombre1: nombre1,
    apellido1: apellido1,
    cedula: cedula,
    email: email,
    fechaNacimiento: fechaNacimiento,
    password: password,
    confirmPassword: confirmPassword,
  );
}

/// Caso de uso: recuperar contraseña.
class RecoverPasswordUseCase {
  RecoverPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, String>> call(String email) =>
      _repository.recoverPassword(email);
}
