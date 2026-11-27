import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';

/// Caso de uso: obtener resumen del portafolio del inversionista.
class GetInversionistaResumenUseCase {
  GetInversionistaResumenUseCase(this._repository);

  final InversionistaRepository _repository;

  Future<Either<Failure, PortfolioSummary>> call() => _repository.getResumen();
}

/// Caso de uso: obtener lista de posiciones del portafolio.
class GetPortafolioUseCase {
  GetPortafolioUseCase(this._repository);

  final InversionistaRepository _repository;

  Future<Either<Failure, List<Position>>> call() => _repository.getPortafolio();
}

/// Caso de uso: obtener alertas del inversionista.
class GetAlertasUseCase {
  GetAlertasUseCase(this._repository);

  final InversionistaRepository _repository;

  Future<Either<Failure, List<Alert>>> call() => _repository.getAlertas();
}

/// Caso de uso: crear una alerta de precio.
class CrearAlertaUseCase {
  CrearAlertaUseCase(this._repository);

  final InversionistaRepository _repository;

  Future<Either<Failure, Alert>> call({
    required String idAccion,
    required String simbolo,
    required double precioObjetivo,
  }) => _repository.crearAlerta(idAccion, simbolo, precioObjetivo);
}

/// Caso de uso: cancelar una alerta por ID.
class CancelarAlertaUseCase {
  CancelarAlertaUseCase(this._repository);

  final InversionistaRepository _repository;

  Future<Either<Failure, String>> call(String id) =>
      _repository.cancelarAlerta(id);
}
