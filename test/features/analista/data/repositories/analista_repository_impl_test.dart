import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/data/datasources/analista_remote_datasource.dart';
import 'package:tourinvest/features/analista/data/repositories_impl/analista_repository_impl.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/entities/reporte_request.dart';
import 'package:tourinvest/features/analista/domain/entities/indicador_liquidez_request.dart';

class MockAnalistaRemoteDatasource extends Mock
    implements AnalistaRemoteDatasource {}

void main() {
  late MockAnalistaRemoteDatasource remote;
  late AnalistaRepositoryImpl repository;

  // Use final instead of const for DateTime
  final reporteDto = Reporte(
    id: 'r1',
    titulo: 'Análisis sector turismo',
    descripcion: 'Resumen del reporte',
    nombreEmpresa: 'GHL Hoteles',
    autor: 'Analista 1',
    fechaGeneracion: DateTime.parse('2026-10-01T10:00:00'),
  );

  final liquidezDto = IndicadorLiquidez(valor: 1.8);

  setUp(() {
    registerFallbackValue(
      const ReporteRequest(idEmpresa: '0', titulo: '', descripcion: ''),
    );
    registerFallbackValue(
      const IndicadorLiquidezRequest(activoCorriente: 0, pasivoCorriente: 0),
    );
    remote = MockAnalistaRemoteDatasource();
    repository = AnalistaRepositoryImpl(remote);
  });

  RequestOptions requestOptions() => RequestOptions(path: '/analista/reportes');

  test('getReportes convierte DTOs a entidades con fecha parseada', () async {
    when(() => remote.getReportes()).thenAnswer((_) async => [reporteDto]);

    final result = await repository.getReportes();

    final reporte = result.fold((_) => null, (l) => l.single);
    expect(reporte?.titulo, 'Análisis sector turismo');
    expect(reporte?.nombreEmpresa, 'GHL Hoteles');
    expect(reporte?.autor, 'Analista 1');
  });

  test('crearReporte retorna Right con reporte en éxito', () async {
    when(() => remote.crearReporte(any())).thenAnswer((_) async => reporteDto);

    final result = await repository.crearReporte(
      idEmpresa: '1',
      titulo: 'T',
      descripcion: 'R',
    );

    expect(result.isRight, isTrue);
    expect(
      result.fold((_) => null, (r) => r.titulo),
      'Análisis sector turismo',
    );
  });

  test('getIndicadoresLiquidez convierte DTOs a entidades', () async {
    when(() => remote.calcularLiquidez(any()))
        .thenAnswer((_) async => liquidezDto);

    final result = await repository.getIndicadoresLiquidez();

    expect(result.fold((_) => null, (l) => l.valor), 1.8);
  });

  test('403 devuelve UnauthorizedFailure', () async {
    when(() => remote.getReportes()).thenThrow(
      DioException(
        type: DioExceptionType.badResponse,
        requestOptions: requestOptions(),
        response: Response(
          requestOptions: requestOptions(),
          statusCode: 403,
          data: {'mensaje': 'Acceso denegado'},
        ),
      ),
    );

    final result = await repository.getReportes();

    result.fold(
      (f) => expect(f, isA<UnauthorizedFailure>()),
      (_) => fail('esperaba falla'),
    );
  });
}
