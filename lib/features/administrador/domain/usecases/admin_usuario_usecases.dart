import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';

/// Caso de uso: listar usuarios del sistema.
class GetUsuariosUseCase {
  GetUsuariosUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, List<AppUser>>> call() => _repository.getUsuarios();
}

/// Caso de uso: suspender un usuario.
class SuspenderUsuarioUseCase {
  SuspenderUsuarioUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, AppUser>> call(String id) =>
      _repository.suspenderUsuario(id);
}

/// Caso de uso: activar un usuario.
class ActivarUsuarioUseCase {
  ActivarUsuarioUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, AppUser>> call(String id) =>
      _repository.activarUsuario(id);
}

/// Caso de uso: crear un usuario.
class CrearUsuarioUseCase {
  CrearUsuarioUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, AppUser>> call(AppUser request, String password) =>
      _repository.crearUsuario(request, password);
}

/// Caso de uso: actualizar un usuario.
class ActualizarUsuarioUseCase {
  ActualizarUsuarioUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, AppUser>> call(String id, AppUser request) =>
      _repository.actualizarUsuario(id, request);
}

/// Caso de uso: eliminar un usuario.
class EliminarUsuarioUseCase {
  EliminarUsuarioUseCase(this._repository);

  final AdminUsuarioRepository _repository;

  Future<Either<Failure, void>> call(String id) =>
      _repository.eliminarUsuario(id);
}
