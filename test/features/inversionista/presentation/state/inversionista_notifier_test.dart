import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/inversionista/presentation/state/inversionista_notifier.dart';

class MockInversionistaRepository extends Mock
    implements InversionistaRepository {}

void main() {
  late MockInversionistaRepository repository;
  late ProviderContainer container;
  late InversionistaNotifier notifier;

  const resumen = PortfolioSummary(
    nombreUsuario: 'Juan Pérez',
    valorTotal: 1100,
    totalInvertido: 1000,
    rendimientoTotalPorcentual: 10,
    posiciones: [],
    alertasActivas: [],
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
    // El Notifier necesita que `build()` se ejecute (dentro de un contenedor)
    // para que `state` quede inicializado antes de llamar a sus métodos.
    container = ProviderContainer(
      overrides: [
        inversionistaNotifierProvider.overrideWith(
          () => InversionistaNotifier(repository),
        ),
      ],
    );
    notifier = container.read(inversionistaNotifierProvider.notifier);
  });

  tearDown(() => container.dispose);

  group('InversionistaNotifier.cargarResumen', () {
    test('transición loading → éxito con resumen', () async {
      when(() => repository.getResumen())
          .thenAnswer((_) async => Either.right(resumen));

      await notifier.cargarResumen();
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.resumen?.valorTotal, 1100);
      expect(notifier.state.error, isNull);
    });

    test('transición loading → error en falla', () async {
      when(() => repository.getResumen()).thenAnswer(
        (_) async => Either<Failure, PortfolioSummary>.left(
          NetworkFailure(message: 'Sin conexión'),
        ),
      );

      await notifier.cargarResumen();
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.resumen, isNull);
      expect(notifier.state.error, isA<NetworkFailure>());
    });
  });

  group('InversionistaNotifier.cancelarAlerta', () {
    test('éxito remueve la alerta de la lista y expone mensaje', () async {
      when(() => repository.getAlertas())
          .thenAnswer((_) async => Either.right([alerta]));
      when(() => repository.cancelarAlerta('1'))
          .thenAnswer((_) async => Either.right('Alerta cancelada'));

      await notifier.cargarAlertas();
      await Future<void>.delayed(Duration.zero);
      expect(notifier.state.alertas, hasLength(1));

      await notifier.cancelarAlerta('1');
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.alertas, hasLength(1));
      expect(notifier.state.alertas.single.activa, isFalse);
      expect(notifier.state.alertas.single.tipo, 'Cancelada');
      expect(notifier.state.cancelMessage, 'Alerta cancelada');
    });

    test('crearAlerta agrega la alerta y expone mensaje', () async {
      when(() => repository.getAlertas())
          .thenAnswer((_) async => Either.right([]));
      when(() => repository.crearAlerta(any(), any(), any()))
          .thenAnswer((_) async => Either.right(alerta));

      await notifier.crearAlerta(
        idAccion: '1',
        simbolo: 'GHL',
        precioObjetivo: 120.0,
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.alertas, hasLength(1));
      expect(notifier.state.error, isNull);
    });

    test('falla conserva la lista y expone el error', () async {
      when(() => repository.getAlertas())
          .thenAnswer((_) async => Either.right([alerta]));
      when(() => repository.cancelarAlerta(any())).thenAnswer(
        (_) async => Either<Failure, String>.left(
          ServerFailure(message: 'No se pudo cancelar'),
        ),
      );

      await notifier.cargarAlertas();
      await notifier.cancelarAlerta('1');
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.alertas, hasLength(1));
      expect(notifier.state.error, isA<ServerFailure>());
    });
  });
}
