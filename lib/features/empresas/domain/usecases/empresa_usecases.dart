import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';

/// Caso de uso: listar empresas disponibles.
class GetEmpresasUseCase {
  GetEmpresasUseCase(this._repository);

  final EmpresaRepository _repository;

  Future<Either<Failure, List<Empresa>>> call() => _repository.getEmpresas();
}

/// Caso de uso: obtener detalle de una empresa por ID.
class GetEmpresaUseCase {
  GetEmpresaUseCase(this._repository);

  final EmpresaRepository _repository;

  Future<Either<Failure, Empresa>> call(String id) =>
      _repository.getEmpresa(id);
}
