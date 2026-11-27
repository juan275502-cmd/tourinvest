import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';

/// Caso de uso: listar reportes del analista.
class GetReportesUseCase {
  GetReportesUseCase(this._repository);

  final AnalistaRepository _repository;

  Future<Either<Failure, List<Reporte>>> call() => _repository.getReportes();
}

/// Caso de uso: crear un reporte.
class CrearReporteUseCase {
  CrearReporteUseCase(this._repository);

  final AnalistaRepository _repository;

  Future<Either<Failure, Reporte>> call({
    required String idEmpresa,
    required String titulo,
    required String descripcion,
  }) => _repository.crearReporte(
    idEmpresa: idEmpresa,
    titulo: titulo,
    descripcion: descripcion,
  );
}

/// Caso de uso: obtener indicadores de liquidez.
class GetIndicadoresLiquidezUseCase {
  GetIndicadoresLiquidezUseCase(this._repository);

  final AnalistaRepository _repository;

  Future<Either<Failure, IndicadorLiquidez>> call() =>
      _repository.getIndicadoresLiquidez();
}
