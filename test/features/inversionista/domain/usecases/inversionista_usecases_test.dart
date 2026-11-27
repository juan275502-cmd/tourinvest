import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/inversionista/domain/usecases/inversionista_usecases.dart';

class MockInversionistaRepository extends Mock
    implements InversionistaRepository {}

void main() {
  late MockInversionistaRepository repository;

  const resumen = PortfolioSummary(
    nombreUsuario: 'Juan Pérez',
    valorTotal: 1100,
    totalInvertido: 1000,
    rendimientoTotalPorcentual: 10,
    posiciones: [],
    alertasActivas: [],
  );

  const posicion = Position(
    nombreEmpresa: 'GHL Hoteles',
    simbolo: 'GHL',
    cantidad: 10,
    precioCompra: 100,
    precioActual: 110,
    valorActual: 110,
  );

  const alerta = Alert(
    id: '1',
    empresa: 'GHL Hoteles',
    simbolo: 'GHL',
    tipo: 'Activa',
    precioObjetivo: 120,
    activa: true,
  );

  setUp(() {
    repository = MockInversionistaRepository();
  });

  test('GetInversionistaResumenUseCase devuelve el resumen', () async {
    when(() => repository.getResumen())
        .thenAnswer((_) async => Either.right(resumen));

    final result = await GetInversionistaResumenUseCase(repository)();

    expect(result.isRight, isTrue);
    expect(result.fold((_) => null, (r) => r.totalInvertido), 1000);
  });

  test('GetPortafolioUseCase devuelve la lista de posiciones', () async {
    when(() => repository.getPortafolio())
        .thenAnswer((_) async => Either.right([posicion]));

    final result = await GetPortafolioUseCase(repository)();

    expect(result.isRight, isTrue);
    expect(result.fold((_) => [], (p) => p), hasLength(1));
  });

  test('GetAlertasUseCase devuelve las alertas', () async {
    when(() => repository.getAlertas())
        .thenAnswer((_) async => Either.right([alerta]));

    final result = await GetAlertasUseCase(repository)();

    expect(result.fold((_) => [], (a) => a), hasLength(1));
  });

  test('CrearAlertaUseCase devuelve alerta y propaga fallas', () async {
    when(() => repository.crearAlerta(any(), any(), any()))
        .thenAnswer((_) async => Either.right(alerta));
    when(() => repository.crearAlerta('999', 'GHL', 0.0)).thenAnswer(
      (_) async =>
          Either.left(NotFoundFailure(message: 'Acción no encontrada')),
    );

    final ok = await CrearAlertaUseCase(repository)(
      idAccion: '1',
      simbolo: 'GHL',
      precioObjetivo: 120.0,
    );
    final ko = await CrearAlertaUseCase(repository)(
      idAccion: '999',
      simbolo: 'GHL',
      precioObjetivo: 0.0,
    );

    expect(ok.fold((_) => null, (a) => a.simbolo), 'GHL');
    expect(ko.isLeft, isTrue);
  });

  test('CancelarAlertaUseCase devuelve mensaje y propaga fallas', () async {
    when(() => repository.cancelarAlerta('1'))
        .thenAnswer((_) async => Either.right('Alerta cancelada'));
    when(() => repository.cancelarAlerta('999')).thenAnswer(
      (_) async =>
          Either.left(NotFoundFailure(message: 'Alerta no encontrada')),
    );

    final ok = await CancelarAlertaUseCase(repository)('1');
    final ko = await CancelarAlertaUseCase(repository)('999');

    expect(ok.fold((_) => '', (m) => m), 'Alerta cancelada');
    expect(ko.isLeft, isTrue);
  });
}
