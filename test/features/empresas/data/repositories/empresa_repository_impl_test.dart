import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/data/datasources/empresa_remote_datasource.dart';
import 'package:tourinvest/features/empresas/data/repositories_impl/empresa_repository_impl.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

class MockEmpresaRemoteDatasource extends Mock
    implements EmpresaRemoteDatasource {}

void main() {
  late MockEmpresaRemoteDatasource remote;
  late EmpresaRepositoryImpl repository;

  const empresaDto = Empresa(
    id: 'e1',
    nombre: 'GHL Hoteles',
    simbolo: 'GHL',
    sector: 'Turismo',
    pais: 'Colombia',
    precio: 3500,
    variacionPorcentual: 2.5,
  );

  setUp(() {
    remote = MockEmpresaRemoteDatasource();
    repository = EmpresaRepositoryImpl(remote);
  });

  RequestOptions requestOptions() =>
      RequestOptions(path: '/empresas');

  test('getEmpresas convierte DTOs a entidades', () async {
    when(() => remote.getEmpresas()).thenAnswer((_) async => [empresaDto]);

    final result = await repository.getEmpresas();

    expect(result.fold((_) => [], (l) => l).single.nombre, 'GHL Hoteles');
  });

  test('getEmpresa convierte DTO a entidad', () async {
    when(() => remote.getEmpresa('e1')).thenAnswer((_) async => empresaDto);

    final result = await repository.getEmpresa('e1');

    expect(result.fold((_) => null, (e) => e.precio), 3500);
  });

  test('404 devuelve NotFoundFailure', () async {
    when(() => remote.getEmpresa('x')).thenThrow(
      DioException(
        type: DioExceptionType.badResponse,
        requestOptions: requestOptions(),
        response: Response(
          requestOptions: requestOptions(),
          statusCode: 404,
          data: {'mensaje': 'Empresa no encontrada'},
        ),
      ),
    );

    final result = await repository.getEmpresa('x');

    result.fold((f) {
      expect(f, isA<NotFoundFailure>());
      expect(f.statusCode, 404);
    }, (_) => fail('esperaba falla'));
  });
}
