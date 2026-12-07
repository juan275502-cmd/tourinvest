import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/data/datasources/analista_remote_datasource.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/entities/indicador_liquidez_request.dart';
import 'package:tourinvest/features/analista/domain/entities/reporte_request.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';

class AnalistaRepositoryImpl implements AnalistaRepository {
  AnalistaRepositoryImpl(this._remote);
  final AnalistaRemoteDatasource _remote;

  Failure _failure(Object error) {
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
    return ServerFailure(
      message: error is FirebaseException
          ? (error.message ?? 'Firebase rechazó la operación (${error.code}).')
          : error.toString(),
    );
  }

  @override
  Future<Either<Failure, List<Reporte>>> getReportes() async {
    try {
      return Either.right(await _remote.getReportes());
    } catch (e) {
      return Either.left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, Reporte>> crearReporte({
    required String idEmpresa,
    required String titulo,
    required String descripcion,
  }) async {
    try {
      return Either.right(
        await _remote.crearReporte(
          ReporteRequest(
            idEmpresa: idEmpresa,
            titulo: titulo,
            descripcion: descripcion,
          ),
        ),
      );
    } catch (e) {
      return Either.left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, IndicadorLiquidez>> getIndicadoresLiquidez() async {
    try {
      return Either.right(await _remote.getIndicador());
    } catch (e) {
      return Either.left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, IndicadorLiquidez>> calcularLiquidez({
    required double activoCorriente,
    required double pasivoCorriente,
  }) async {
    try {
      return Either.right(
        await _remote.calcularLiquidez(
          IndicadorLiquidezRequest(
            activoCorriente: activoCorriente,
            pasivoCorriente: pasivoCorriente,
          ),
        ),
      );
    } catch (e) {
      return Either.left(_failure(e));
    }
  }
}
