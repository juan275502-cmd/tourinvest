import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/data/datasources/empresa_remote_datasource.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';

/// Implementación del repositorio de empresas.
class EmpresaRepositoryImpl implements EmpresaRepository {
  EmpresaRepositoryImpl(this._remote);

  final EmpresaRemoteDatasource _remote;

  Failure _mapError(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final message = _responseMessage(error);

      if (statusCode == 404) {
        return NotFoundFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == 401 || statusCode == 403) {
        return UnauthorizedFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == 400 || statusCode == 422) {
        return ValidationFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == null) {
        return NetworkFailure(message: message);
      }
      return ServerFailure(message: message, statusCode: statusCode);
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return const UnauthorizedFailure(
        message: 'No tienes permisos para consultar empresas.',
      );
    }
    return ServerFailure(
      message: error is FirebaseException
          ? (error.message ?? 'Firebase rechazó la operación (${error.code}).')
          : error.toString(),
    );
  }

  String _responseMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['mensaje'] ?? data['message'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    final statusCode = error.response?.statusCode;
    if (statusCode == 404) return 'La empresa solicitada no existe.';
    if (statusCode == 401) return 'Debes iniciar sesión para continuar.';
    if (statusCode == 403) {
      return 'No tienes permisos para realizar esta operación.';
    }
    if (statusCode == 400 || statusCode == 422) {
      return 'Los datos enviados no son válidos.';
    }
    if (statusCode != null && statusCode >= 500) {
      return 'El servidor no pudo completar la operación.';
    }
    return error.message ?? 'No fue posible conectar con el servicio.';
  }

  @override
  Future<Either<Failure, List<Empresa>>> getEmpresas() async {
    try {
      final dtos = await _remote.getEmpresas();
      return Either.right(dtos);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Empresa>> getEmpresa(String id) async {
    try {
      final dto = await _remote.getEmpresa(id);
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Empresa>> crearEmpresa(Empresa empresa) async {
    try {
      return Either.right(await _remote.crearEmpresa(empresa));
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Empresa>> actualizarEmpresa(Empresa empresa) async {
    try {
      return Either.right(await _remote.actualizarEmpresa(empresa));
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> eliminarEmpresa(
    String id,
    String simbolo,
  ) async {
    try {
      await _remote.eliminarEmpresa(id, simbolo);
      return Either.right(null);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }
}
