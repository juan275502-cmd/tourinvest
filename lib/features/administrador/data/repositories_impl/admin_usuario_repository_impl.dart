import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/data/datasources/admin_usuario_remote_datasource.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';

/// Implementación del repositorio de administración de usuarios.
class AdminUsuarioRepositoryImpl implements AdminUsuarioRepository {
  AdminUsuarioRepositoryImpl(this._remote);

  final AdminUsuarioRemoteDatasource _remote;

  Failure _mapError(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        return UnauthorizedFailure(
          message: error.response?.data is Map
              ? (error.response?.data['mensaje']?.toString() ??
                    'No tienes permisos para esta operación.')
              : 'No tienes permisos para esta operación.',
          statusCode: statusCode,
        );
      }
      if (statusCode == 404) {
        return NotFoundFailure(
          message: 'El recurso solicitado no existe.',
          statusCode: statusCode,
        );
      }
      if (statusCode != null && statusCode >= 400 && statusCode < 500) {
        return ValidationFailure(
          message: 'La solicitud no pudo ser procesada.',
          statusCode: statusCode,
        );
      }
      if (statusCode == null) {
        return NetworkFailure(message: error.message ?? 'Error de conexión.');
      }
      return ServerFailure(
        message: 'Error del servidor.',
        statusCode: statusCode,
      );
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return const UnauthorizedFailure(
        message: 'No tienes permisos para esta operación.',
      );
    }
    return ServerFailure(
      message: error is FirebaseException
          ? (error.message ?? 'Firebase rechazó la operación (${error.code}).')
          : error.toString(),
    );
  }

  @override
  Future<Either<Failure, List<AppUser>>> getUsuarios() async {
    try {
      final dtos = await _remote.getUsuarios();
      return Either.right(dtos.toList());
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> suspenderUsuario(String id) async {
    try {
      final dto = await _remote.suspenderUsuario(id);
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> crearUsuario(
    AppUser request,
    String password,
  ) async {
    try {
      final dto = await _remote.crearUsuario(request, password);
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> activarUsuario(String id) async {
    try {
      final dto = await _remote.activarUsuario(id);
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> actualizarUsuario(
    String id,
    AppUser request,
  ) async {
    try {
      final dto = await _remote.actualizarUsuario(id, request);
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> eliminarUsuario(String id) async {
    try {
      await _remote.eliminarUsuario(id);
      return Either.right(null);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }
}
