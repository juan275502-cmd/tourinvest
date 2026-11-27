import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';

/// Contrato del repositorio de administración de usuarios.
abstract class AdminUsuarioRepository {
  Future<Either<Failure, List<AppUser>>> getUsuarios();
  Future<Either<Failure, AppUser>> suspenderUsuario(String id);
  Future<Either<Failure, AppUser>> activarUsuario(String id);
  Future<Either<Failure, AppUser>> crearUsuario(
    AppUser request,
    String password,
  );
  Future<Either<Failure, AppUser>> actualizarUsuario(
    String id,
    AppUser request,
  );
  Future<Either<Failure, void>> eliminarUsuario(String id);
}
