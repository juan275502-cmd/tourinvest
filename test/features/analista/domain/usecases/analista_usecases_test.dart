import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';
import 'package:tourinvest/features/analista/domain/usecases/analista_usecases.dart';

class MockAnalistaRepository extends Mock implements AnalistaRepository {}

void main() {
  late MockAnalistaRepository repository;

  const liquidez = IndicadorLiquidez(valor: 1.8);

  setUp(() {
    repository = MockAnalistaRepository();
  });

  test('GetReportesUseCase devuelve los reportes', () async {
    final reporteConFecha = Reporte(
      id: 'r1',
      titulo: 'Análisis sector turismo',
      descripcion: 'Resumen del reporte',
      nombreEmpresa: 'GHL Hoteles',
      autor: 'Analista 1',
      fechaGeneracion: DateTime(2026, 10, 1),
    );
    when(() => repository.getReportes())
        .thenAnswer((_) async => Either.right([reporteConFecha]));

    final result = await GetReportesUseCase(repository)();

    expect(result.fold((_) => [], (l) => l), hasLength(1));
    verify(() => repository.getReportes()).called(1);
  });

  test('CrearReporteUseCase delega idEmpresa/titulo/descripcion', () async {
    when(
      () => repository.crearReporte(
        idEmpresa: any(named: 'idEmpresa'),
        titulo: any(named: 'titulo'),
        descripcion: any(named: 'descripcion'),
      ),
    ).thenAnswer(
      (_) async => Either.right(
        Reporte(
          id: 'r2',
          titulo: 'T',
          descripcion: 'R',
          nombreEmpresa: 'E',
          autor: 'A',
          fechaGeneracion: DateTime.now(),
        ),
      ),
    );

    final result = await CrearReporteUseCase(repository)(
      idEmpresa: '1',
      titulo: 'T',
      descripcion: 'R',
    );

    expect(result.isRight, isTrue);
    verify(
      () => repository.crearReporte(
        idEmpresa: '1',
        titulo: 'T',
        descripcion: 'R',
      ),
    ).called(1);
  });

  test('GetIndicadoresLiquidezUseCase devuelve indicadores', () async {
    when(() => repository.getIndicadoresLiquidez())
        .thenAnswer((_) async => Either.right(liquidez));

    final result = await GetIndicadoresLiquidezUseCase(repository)();

    expect(result.fold((_) => null, (l) => l.valor), 1.8);
  });

  test('propaga falla del repositorio', () async {
    when(() => repository.getReportes()).thenAnswer(
      (_) async => Either.left(ServerFailure(message: 'Error interno')),
    );

    final result = await GetReportesUseCase(repository)();
    expect(result.isLeft, isTrue);
  });
}
