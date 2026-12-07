import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';
import 'package:tourinvest/features/administrador/presentation/state/admin_notifier.dart';

class MockAdminUsuarioRepository extends Mock
    implements AdminUsuarioRepository {}

void main() {
  late MockAdminUsuarioRepository repository;
  late ProviderContainer container;
  late AdminNotifier notifier;

  const usuario = AppUser(
    id: 'u1',
    nombre: 'Marlen',
    correo: 'marlen@tourinvest.com',
    rol: 'ANALISTA',
    estado: 'Activo',
  );

  setUp(() {
    repository = MockAdminUsuarioRepository();
    container = ProviderContainer(
      overrides: [
        adminNotifierProvider.overrideWith(() => AdminNotifier(repository)),
      ],
    );
    notifier = container.read(adminNotifierProvider.notifier);
  });

  tearDown(() => container.dispose());

  test('cargarUsuarios: loading -> éxito con lista', () async {
    when(() => repository.getUsuarios())
        .thenAnswer((_) async => Either.right([usuario]));

    await notifier.cargarUsuarios();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.usuarios, hasLength(1));
    expect(notifier.state.error, isNull);
  });

  test(
    'suspenderUsuario: actualiza el estado local a inactivo con mensaje',
    () async {
      when(() => repository.getUsuarios())
          .thenAnswer((_) async => Either.right([usuario]));
      when(() => repository.suspenderUsuario('u1'))
          .thenAnswer((_) async => Either.right(usuario));

      await notifier.cargarUsuarios();
      await notifier.suspenderUsuario('u1');
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.usuarios.single.activo, isFalse);
      expect(notifier.state.actionMessage, 'Usuario suspendido.');
    },
  );

  test(
    'activarUsuario: actualiza el estado local a activo con mensaje',
    () async {
      const inactivo = AppUser(
        id: 'u1',
        nombre: 'Marlen',
        correo: 'marlen@tourinvest.com',
        rol: 'ANALISTA',
        estado: 'Suspendido',
      );
      when(() => repository.getUsuarios())
          .thenAnswer((_) async => Either.right([inactivo]));
      when(() => repository.activarUsuario('u1'))
          .thenAnswer((_) async => Either.right(usuario));

      await notifier.cargarUsuarios();
      await notifier.activarUsuario('u1');
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.usuarios.single.activo, isTrue);
      expect(notifier.state.actionMessage, 'Usuario activado.');
    },
  );

  test('falla expone error y conserva la lista previa', () async {
    when(() => repository.getUsuarios())
        .thenAnswer((_) async => Either.right([usuario]));
    await notifier.cargarUsuarios();
    await Future<void>.delayed(Duration.zero);

    when(() => repository.suspenderUsuario(any())).thenAnswer(
      (_) async => Either.left(const ServerFailure(message: 'boom')),
    );
    await notifier.suspenderUsuario('u1');
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.usuarios, hasLength(1));
    expect(notifier.state.usuarios.single.activo, isTrue);
    expect(notifier.state.error, isA<ServerFailure>());
  });

  group('protección contra bucle de recarga', () {
    test(
      'cargarUsuarios solo llama a getUsuarios una vez por invocación',
      () async {
        when(() => repository.getUsuarios())
            .thenAnswer((_) async => Either.right([usuario]));

        await notifier.cargarUsuarios();
        await Future<void>.delayed(Duration.zero);

        verify(() => repository.getUsuarios()).called(1);
      },
    );

    test(
      'cargarUsuarios no genera peticiones automáticas al cambiar estado',
      () async {
        when(() => repository.getUsuarios())
            .thenAnswer((_) async => Either.right([usuario]));

        await notifier.cargarUsuarios();
        await Future<void>.delayed(Duration.zero);
        verify(() => repository.getUsuarios()).called(1);

        verifyNoMoreInteractions(repository);

        await notifier.cargarUsuarios();
        await Future<void>.delayed(Duration.zero);
        verify(() => repository.getUsuarios()).called(1);
      },
    );
  });
}
