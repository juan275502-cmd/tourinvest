import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/data/datasources/inversionista_remote_datasource.dart';
import 'package:tourinvest/features/inversionista/data/models/inversionista_models.dart';
import 'package:tourinvest/features/inversionista/data/repositories_impl/inversionista_repository_impl.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';

class MockInversionistaRemoteDatasource extends Mock
    implements InversionistaRemoteDatasource {}

void main() {
  late MockInversionistaRemoteDatasource remote;
  late InversionistaRepositoryImpl repository;

  const resumenDto = PortfolioSummary(
    nombreUsuario: 'Juan Pérez',
    valorTotal: 1100,
    totalInvertido: 1000,
    rendimientoTotalPorcentual: 10,
    posiciones: [],
    alertasActivas: [],
  );

  const posicionDto = Position(
    nombreEmpresa: 'GHL Hoteles',
    simbolo: 'GHL',
    cantidad: 10,
    precioCompra: 100,
    precioActual: 110,
    valorActual: 1100,
    rendimientoPorcentual: 10,
  );

  const alertaDto = AlertResumen(
    id: '1',
    empresa: 'GHL',
    simbolo: 'GHL',
    tipo: 'Activa',
    precioObjetivo: 120,
    activa: true,
  );

  setUpAll(() {
    // mocktail requiere un valor fallback para tipos personalizados usados
    // con `any()` (como AlertaRequest) para mantener el null safety.
    registerFallbackValue(
      const AlertaRequest(idAccion: '0', precioObjetivo: 0),
    );
  });

  setUp(() {
    remote = MockInversionistaRemoteDatasource();
    repository = InversionistaRepositoryImpl(remote);
  });

  RequestOptions requestOptions() =>
      RequestOptions(path: '/inversionista/resumen');

  test('getResumen convierte DTO a entidad', () async {
    when(() => remote.getResumen()).thenAnswer((_) async => resumenDto);

    final result = await repository.getResumen();

    expect(result.isRight, isTrue);
    expect(result.fold((_) => null, (r) => r.valorTotal), 1100);
  });

  test('getPortafolio convierte lista de DTOs a entidades', () async {
    when(() => remote.getPortafolio())
        .thenAnswer((_) async => const [posicionDto]);

    final result = await repository.getPortafolio();

    expect(result.fold((_) => [], (p) => p).single.simbolo, 'GHL');
  });

  test('getAlertas convierte lista de DTOs a entidades', () async {
    when(() => remote.getAlertas()).thenAnswer((_) async => const [alertaDto]);

    final result = await repository.getAlertas();

    expect(result.fold((_) => [], (a) => a).single.id, '1');
  });

  test('crearAlerta convierte DTO a entidad', () async {
    when(() => remote.crearAlerta(any())).thenAnswer((_) async => 'alerta-id');

    final result = await repository.crearAlerta('1', 'GHL', 120.0);

    expect(result.isRight, isTrue);
    expect(result.fold((_) => null, (a) => a.id), 'alerta-id');
  });

  test('cancelarAlerta devuelve el mensaje del servidor', () async {
    when(() => remote.cancelarAlerta('1'))
        .thenAnswer((_) async => 'Alerta cancelada');

    final result = await repository.cancelarAlerta('1');

    expect(result.fold((_) => '', (m) => m), 'Alerta cancelada');
  });

  test('error de conexión devuelve NetworkFailure', () async {
    when(() => remote.getResumen()).thenThrow(
      DioException(
        type: DioExceptionType.connectionError,
        requestOptions: requestOptions(),
      ),
    );

    final result = await repository.getResumen();

    result.fold(
      (f) => expect(f, isA<NetworkFailure>()),
      (_) => fail('esperaba falla'),
    );
  });

  test('error 500 devuelve ServerFailure con mensaje', () async {
    when(() => remote.getResumen()).thenThrow(
      DioException(
        type: DioExceptionType.badResponse,
        requestOptions: requestOptions(),
        response: Response(
          requestOptions: requestOptions(),
          statusCode: 500,
          data: {'mensaje': 'Error interno'},
        ),
      ),
    );

    final result = await repository.getResumen();

    result.fold((f) {
      expect(f, isA<ServerFailure>());
      expect(f.message, 'Error interno');
    }, (_) => fail('esperaba falla'));
  });
}
