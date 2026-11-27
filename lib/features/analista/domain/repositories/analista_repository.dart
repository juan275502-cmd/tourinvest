import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';

/// Contrato del repositorio del analista.
abstract class AnalistaRepository {
  Future<Either<Failure, List<Reporte>>> getReportes();
  Future<Either<Failure, Reporte>> crearReporte({
    required String idEmpresa,
    required String titulo,
    required String descripcion,
  });
  Future<Either<Failure, IndicadorLiquidez>> getIndicadoresLiquidez();
  Future<Either<Failure, IndicadorLiquidez>> calcularLiquidez({
    required double activoCorriente,
    required double pasivoCorriente,
  });
}
