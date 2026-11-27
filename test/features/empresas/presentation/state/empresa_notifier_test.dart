import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';

class MockEmpresaRepository extends Mock implements EmpresaRepository {}

void main() {
  late MockEmpresaRepository repository;
  late ProviderContainer container;
  late EmpresaNotifier notifier;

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
    // El Notifier necesita que `build()` se ejecute (dentro de un contenedor)
    // para que `state` quede inicializado antes de llamar a sus métodos.
    container = ProviderContainer(
      overrides: [
        empresaNotifierProvider.overrideWith(() => EmpresaNotifier(repository)),
      ],
    );
    notifier = container.read(empresaNotifierProvider.notifier);
  });

  tearDown(() => container.dispose);

  test('cargarEmpresas: loading → éxito con lista', () async {
    when(() => repository.getEmpresas())
        .thenAnswer((_) async => Either.right([empresa]));

    await notifier.cargarEmpresas();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.empresas, hasLength(1));
    expect(notifier.state.error, isNull);
  });

  test('cargarEmpresa: expone la empresa seleccionada', () async {
    when(() => repository.getEmpresa('e1'))
        .thenAnswer((_) async => Either.right(empresa));

    await notifier.cargarEmpresa('e1');
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.empresaSeleccionada?.simbolo, 'GHL');
  });

  test('error deja isLoading en false y expone falla', () async {
    when(() => repository.getEmpresas())
        .thenAnswer((_) async => Either.left(ServerFailure(message: 'boom')));

    await notifier.cargarEmpresas();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.isLoading, isFalse);
    expect(notifier.state.empresas, isEmpty);
    expect(notifier.state.error, isA<ServerFailure>());
  });

  test('clearError limpia el error', () async {
    when(() => repository.getEmpresas())
        .thenAnswer((_) async => Either.left(ServerFailure(message: 'boom')));
    await notifier.cargarEmpresas();
    await Future<void>.delayed(Duration.zero);

    notifier.clearError();
    expect(notifier.state.error, isNull);
  });
}
