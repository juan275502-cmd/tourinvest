import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

/// Contrato del repositorio del inversionista.
abstract class InversionistaRepository {
  Future<Either<Failure, PortfolioSummary>> getResumen();
  Future<Either<Failure, List<Position>>> getPortafolio();
  Future<Either<Failure, Position>> invertir(Empresa empresa, int cantidad);
  Future<Either<Failure, List<Alert>>> getAlertas();
  Future<Either<Failure, Alert>> crearAlerta(
    String idAccion,
    String simbolo,
    double precioObjetivo,
  );
  Future<Either<Failure, String>> cancelarAlerta(String id);
}
