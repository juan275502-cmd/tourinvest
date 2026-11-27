import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';
import 'package:tourinvest/features/analista/presentation/state/analista_notifier.dart';

class MockAnalistaRepository extends Mock implements AnalistaRepository {}

void main() {
  late MockAnalistaRepository repository;
  late ProviderContainer container;
  late AnalistaNotifier notifier;

  const liquidez = IndicadorLiquidez(valor: 1.8);

  setUp(() {
    repository = MockAnalistaRepository();
    // El Notifier necesita que `build()` se ejecute (dentro de un contenedor)
    // para que `state` quede inicializado antes de llamar a sus métodos.
    container = ProviderContainer(
      overrides: [
        analistaNotifierProvider.overrideWith(
          () => AnalistaNotifier(repository),
        ),
      ],
    );
    notifier = container.read(analistaNotifierProvider.notifier);
  });

  tearDown(() => container.dispose);

  Reporte reporte() => Reporte(
    id: 'r1',
    titulo: 'Análisis sector turismo',
    descripcion: 'Resumen del reporte',
    nombreEmpresa: 'GHL Hoteles',
    autor: 'Analista 1',
    fechaGeneracion: DateTime(2026, 10, 1),
  );

  test('cargarReportes: loading → éxito', () async {
    when(() => repository.getReportes())
        .thenAnswer((_) async => Either.right([reporte()]));

    await notifier.cargarReportes();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.reportes, hasLength(1));
    expect(notifier.state.error, isNull);
  });

  test('cargarIndicadores: expone el indicador', () async {
    when(() => repository.getIndicadoresLiquidez())
        .thenAnswer((_) async => Either.right(liquidez));

    await notifier.cargarIndicadores();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.indicador, isNotNull);
    expect(notifier.state.indicador?.valor, 1.8);
  });

  test('crearReporte: expone mensaje de éxito', () async {
    when(
      () => repository.crearReporte(
        idEmpresa: any(named: 'idEmpresa'),
        titulo: any(named: 'titulo'),
        descripcion: any(named: 'descripcion'),
      ),
    ).thenAnswer((_) async => Either.right(reporte()));

    await notifier.crearReporte(idEmpresa: '1', titulo: 'T', descripcion: 'R');
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.crearReporteMessage, isNotNull);
    expect(notifier.state.error, isNull);
  });

  test('crearReporte: falla expone error sin mensaje', () async {
    when(
      () => repository.crearReporte(
        idEmpresa: any(named: 'idEmpresa'),
        titulo: any(named: 'titulo'),
        descripcion: any(named: 'descripcion'),
      ),
    ).thenAnswer(
      (_) async => Either.left(ValidationFailure(message: 'Datos inválidos')),
    );

    await notifier.crearReporte(idEmpresa: '0', titulo: '', descripcion: '');
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.error, isA<ValidationFailure>());
    expect(notifier.state.crearReporteMessage, isNull);
  });
}
