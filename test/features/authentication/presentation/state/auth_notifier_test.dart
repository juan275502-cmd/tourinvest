//test/features/authentication/presentation/state/auth_notifier_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late ProviderContainer container;

  const user = User(
    id: 'uid-1',
    nombre1: 'Juan',
    correo: 'juan@tourinvest.com',
    rol: 'Administrador',
    token: 'uid-1',
    canVerifyRoles: true,
  );

  AuthNotifier crear({User? persisted}) {
    when(() => repository.currentUser).thenReturn(persisted);
    when(() => repository.isAuthenticated).thenReturn(persisted != null);
    container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(() => AuthNotifier(repository)),
      ],
    );
    addTearDown(container.dispose);
    return container.read(authNotifierProvider.notifier);
  }

  AuthState leer() => container.read(authNotifierProvider);

  setUp(() => repository = MockAuthRepository());

  test('build: sin sesión persistida estado vacío', () {
    crear();
    expect(leer().isAuthenticated, isFalse);
    expect(leer().rol, isNull);
  });

  test('build: restaura sesión persistida', () {
    crear(persisted: user);
    expect(leer().user, user);
    expect(leer().rol, 'Administrador');
    expect(leer().canVerifyRoles, isTrue);
  });

  group('login', () {
    test('éxito: guarda usuario y recorta el email', () async {
      final notifier = crear();
      when(() => repository.login('juan@tourinvest.com', 'pw'))
          .thenAnswer((_) async => Either.right(user));

      await notifier.login('  juan@tourinvest.com  ', 'pw');

      expect(leer().user, user);
      expect(leer().isLoading, isFalse);
      expect(leer().error, isNull);
    });

    test('falla: expone Failure y no autentica', () async {
      final notifier = crear();
      when(() => repository.login(any(), any())).thenAnswer(
        (_) async =>
            Either.left(ServerFailure(message: 'Credenciales inválidas')),
      );

      await notifier.login('a@b.com', 'bad');

      expect(leer().error?.message, 'Credenciales inválidas');
      expect(leer().isAuthenticated, isFalse);
      expect(leer().isLoading, isFalse);
    });

    test('excepción inesperada se convierte en ServerFailure', () async {
      final notifier = crear();
      when(() => repository.login(any(), any()))
          .thenThrow(StateError('cuenta suspendida'));

      await notifier.login('a@b.com', 'pw');

      expect(leer().error, isA<ServerFailure>());
      expect(leer().isLoading, isFalse);
    });
  });

  test('loginWithGoogle: éxito', () async {
    final notifier = crear();
    when(() => repository.loginWithGoogle())
        .thenAnswer((_) async => Either.right(user));

    await notifier.loginWithGoogle();

    expect(leer().user, user);
  });

  group('register', () {
    Future<void> registrar(AuthNotifier n) => n.register(
      nombre1: 'Juan',
      apellido1: 'Pérez',
      cedula: '123',
      email: 'juan@tourinvest.com',
      fechaNacimiento: '1990-05-10',
      password: 'pw',
      confirmPassword: 'pw',
    );

    void stubRegister(Either<Failure, void> r) => when(
      () => repository.register(
        nombre1: any(named: 'nombre1'),
        apellido1: any(named: 'apellido1'),
        cedula: any(named: 'cedula'),
        email: any(named: 'email'),
        fechaNacimiento: any(named: 'fechaNacimiento'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ).thenAnswer((_) async => r);

    test('falla: expone el error', () async {
      final notifier = crear();
      stubRegister(Either.left(ServerFailure(message: 'email en uso')));

      await registrar(notifier);

      expect(leer().error?.message, 'email en uso');
    });

    test('éxito limpia un error previo', () async {
      final notifier = crear();
      stubRegister(Either.left(ServerFailure(message: 'email en uso')));
      await registrar(notifier);

      stubRegister(Either.right(null));
      await registrar(notifier);

      expect(leer().error, isNull);
      expect(leer().isLoading, isFalse);
    });
  });

  group('recoverPassword', () {
    test('éxito: expone mensaje y recorta el email', () async {
      final notifier = crear();
      when(() => repository.recoverPassword('a@b.com'))
          .thenAnswer((_) async => Either.right('enviado'));

      await notifier.recoverPassword(' a@b.com ');

      expect(leer().recoverMessage, 'enviado');
      expect(leer().error, isNull);
    });

    test('nuevo intento limpia mensaje y error anteriores', () async {
      final notifier = crear();
      when(() => repository.recoverPassword(any()))
          .thenAnswer((_) async => Either.left(ServerFailure(message: 'x')));
      await notifier.recoverPassword('a@b.com');
      expect(leer().error, isNotNull);

      when(() => repository.recoverPassword(any()))
          .thenAnswer((_) async => Either.right('ok'));
      await notifier.recoverPassword('a@b.com');

      expect(leer().error, isNull);
      expect(leer().recoverMessage, 'ok');
    });
  });

  group('logout y clearError', () {
    test('logout resetea el estado', () async {
      final notifier = crear(persisted: user);
      when(() => repository.logout())
          .thenAnswer((_) async => Either.right(null));

      await notifier.logout();

      expect(leer().isAuthenticated, isFalse);
    });

    test('logout resetea aunque el repositorio lance', () async {
      final notifier = crear(persisted: user);
      when(() => repository.logout()).thenThrow(Exception('net'));

      await notifier.logout();

      expect(leer().isAuthenticated, isFalse);
    });

    test('clearError quita el error', () async {
      final notifier = crear();
      when(() => repository.login(any(), any()))
          .thenAnswer((_) async => Either.left(ServerFailure(message: 'x')));
      await notifier.login('a@b.com', 'pw');

      notifier.clearError();

      expect(leer().error, isNull);
    });
  });
}
