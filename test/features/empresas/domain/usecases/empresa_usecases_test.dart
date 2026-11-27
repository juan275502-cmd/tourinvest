import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/domain/usecases/empresa_usecases.dart';

class MockEmpresaRepository extends Mock implements EmpresaRepository {}

void main() {
  late MockEmpresaRepository repository;

  const empresa = Empresa(
    id: 'e1',
    nombre: 'GHL Hoteles',
    simbolo: 'GHL',
    sector: 'Turismo',
    pais: 'Colombia',
    precio: 3500,
    variacionPorcentual: 2.5,
  );

  setUp(() {
    repository = MockEmpresaRepository();
  });

  test('GetEmpresasUseCase devuelve el listado', () async {
    when(() => repository.getEmpresas())
        .thenAnswer((_) async => Either.right([empresa]));

    final result = await GetEmpresasUseCase(repository)();

    expect(result.fold((_) => [], (l) => l), hasLength(1));
    verify(() => repository.getEmpresas()).called(1);
  });

  test('GetEmpresaUseCase devuelve el detalle por id', () async {
    when(() => repository.getEmpresa('e1'))
        .thenAnswer((_) async => Either.right(empresa));

    final result = await GetEmpresaUseCase(repository)('e1');

    expect(result.fold((_) => null, (e) => e.simbolo), 'GHL');
    verify(() => repository.getEmpresa('e1')).called(1);
  });

  test('propaga falla 404 del repositorio', () async {
    when(() => repository.getEmpresa('no-existe')).thenAnswer(
      (_) async =>
          Either.left(NotFoundFailure(message: 'Empresa no encontrada')),
    );

    final result = await GetEmpresaUseCase(repository)('no-existe');

    expect(result.isLeft, isTrue);
  });
}
