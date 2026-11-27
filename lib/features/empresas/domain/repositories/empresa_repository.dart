import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

/// Contrato del repositorio de empresas.
abstract class EmpresaRepository {
  Future<Either<Failure, List<Empresa>>> getEmpresas();
  Future<Either<Failure, Empresa>> getEmpresa(String id);
  Future<Either<Failure, Empresa>> crearEmpresa(Empresa empresa);
  Future<Either<Failure, Empresa>> actualizarEmpresa(Empresa empresa);
  Future<Either<Failure, void>> eliminarEmpresa(String id, String simbolo);
}
