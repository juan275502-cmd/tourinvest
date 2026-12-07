import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/data/datasources/inversionista_remote_datasource.dart';
import 'package:tourinvest/features/inversionista/data/models/inversionista_models.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

/// Implementación del repositorio del inversionista.
class InversionistaRepositoryImpl implements InversionistaRepository {
  InversionistaRepositoryImpl(this._remote);

  final InversionistaRemoteDatasource _remote;

  Failure _mapError(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      var message = error.message ?? 'No fue posible completar la operación.';
      if (data is Map<String, dynamic>) {
        final responseMessage =
            data['mensaje'] ?? data['message'] ?? data['error'];
        if (responseMessage is String && responseMessage.trim().isNotEmpty) {
          message = responseMessage;
        }
      }
      if (statusCode == 404) {
        return NotFoundFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == 401 || statusCode == 403) {
        return UnauthorizedFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == 400 || statusCode == 422) {
        return ValidationFailure(message: message, statusCode: statusCode);
      }
      if (statusCode == null) return NetworkFailure(message: message);
      return ServerFailure(message: message, statusCode: statusCode);
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return const UnauthorizedFailure(
        message: 'Inicia sesión para usar tu portafolio.',
      );
    }
    return ServerFailure(
      message: error is FirebaseException
          ? (error.message ?? 'Firebase rechazó la operación (${error.code}).')
          : error.toString(),
    );
  }

  @override
  Future<Either<Failure, PortfolioSummary>> getResumen() async {
    try {
      final dto = await _remote.getResumen();
      return Either.right(dto);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, List<Position>>> getPortafolio() async {
    try {
      final dtos = await _remote.getPortafolio();
      return Either.right(dtos);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Position>> invertir(
    Empresa empresa,
    int cantidad,
  ) async {
    try {
      return Either.right(await _remote.invertir(empresa, cantidad));
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, List<Alert>>> getAlertas() async {
    try {
      final dtos = await _remote.getAlertas();
      final alertas = dtos
          .map(
            (d) => Alert(
              id: d.id,
              empresa: d.empresa,
              simbolo: d.simbolo,
              tipo: d.tipo,
              precioObjetivo: d.precioObjetivo,
              activa: d.activa,
            ),
          )
          .toList();
      return Either.right(alertas);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Alert>> crearAlerta(
    String idAccion,
    String simbolo,
    double precioObjetivo,
  ) async {
    try {
      final dto = await _remote.crearAlerta(
        AlertaRequest(
          idAccion: idAccion,
          precioObjetivo: precioObjetivo,
          simbolo: simbolo,
        ),
      );
      return Either.right(
        Alert(
          id: dto,
          empresa: simbolo,
          simbolo: simbolo,
          tipo: 'Activa',
          precioObjetivo: precioObjetivo,
          activa: true,
        ),
      );
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, String>> cancelarAlerta(String id) async {
    try {
      final mensaje = await _remote.cancelarAlerta(id);
      return Either.right(mensaje);
    } catch (e) {
      return Either.left(_mapError(e));
    }
  }
}
