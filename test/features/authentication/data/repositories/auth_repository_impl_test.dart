//test/features/authentication/data/repositories/auth_repository_impl_test.dart

import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:tourinvest/features/authentication/data/repositories_impl/auth_repository_impl.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart'
    as app_user;

class MockAuthRemote extends Mock implements AuthRemoteDatasource {}

void main() {
  late MockAuthRemote remote;
  late SharedPreferences prefs;
  late AuthRepositoryImpl repository;

  const user = app_user.User(
    id: 'uid-1',
    nombre1: 'Juan',
    correo: 'juan@tourinvest.com',
    rol: 'Inversionista',
    token: 'uid-1',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    remote = MockAuthRemote();
    repository = AuthRepositoryImpl(remote, prefs);
  });

  group('login', () {
    test('éxito: guarda token y usuario en prefs', () async {
      when(() => remote.signInWithEmailAndPassword(any(), any()))
          .thenAnswer((_) async => 'uid-1');
      when(() => remote.loadCurrentUser()).thenAnswer((_) async => user);

      final result = await repository.login('juan@tourinvest.com', 'pw');

      expect(result.isRight, isTrue);
      expect(repository.isAuthenticated, isTrue);
      expect(repository.currentUser?.correo, 'juan@tourinvest.com');
    });

    test(
      'Exception del datasource → ServerFailure sin guardar sesión',
      () async {
        when(() => remote.signInWithEmailAndPassword(any(), any()))
            .thenThrow(Exception('invalid-credential'));

        final result = await repository.login('x@y.com', 'bad');

        expect(result.isLeft, isTrue);
        expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
        expect(repository.isAuthenticated, isFalse);
      },
    );

    test('cuenta suspendida devuelve UnauthorizedFailure', () async {
      when(() => remote.signInWithEmailAndPassword(any(), any()))
          .thenAnswer((_) async => 'uid-1');
      when(() => remote.loadCurrentUser())
          .thenThrow(StateError('La cuenta está suspendida.'));

      final result = await repository.login('a@b.com', 'pw');

      expect(result.isLeft, isTrue);
      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnauthorizedFailure>(),
      );
      expect(repository.isAuthenticated, isFalse);
    });
  });

  group('loginWithGoogle', () {
    test('usuario null → login cancelado', () async {
      when(() => remote.signInWithGoogle()).thenAnswer((_) async => null);

      final result = await repository.loginWithGoogle();

      expect(
        result.fold((f) => f.message, (_) => ''),
        'Login cancelado por el usuario',
      );
    });

    test('FirebaseAuthException se traduce a mensaje en español', () async {
      when(() => remote.signInWithGoogle())
          .thenThrow(FirebaseAuthException(code: 'user-disabled'));

      final result = await repository.loginWithGoogle();

      expect(result.fold((f) => f.message, (_) => ''), 'Usuario deshabilitado');
    });

    test('éxito guarda sesión', () async {
      when(() => remote.signInWithGoogle()).thenAnswer((_) async => user);

      final result = await repository.loginWithGoogle();

      expect(result.isRight, isTrue);
      expect(repository.currentUser?.id, 'uid-1');
    });
  });

  group('register', () {
    Future<dynamic> registrar() => repository.register(
      nombre1: 'Juan',
      apellido1: 'Pérez',
      cedula: '123',
      email: 'juan@tourinvest.com',
      fechaNacimiento: '1990-05-10',
      password: 'pw',
      confirmPassword: 'pw',
    );

    test('éxito con usuario cargado guarda sesión', () async {
      when(
        () => remote.registerWithEmailAndPassword(
          any(),
          any(),
          any(),
          any(),
          any(),
          any(),
        ),
      ).thenAnswer((_) async => 'uid-1');
      when(() => remote.loadCurrentUser()).thenAnswer((_) async => user);

      final result = await registrar();

      expect(result.isRight, isTrue);
      expect(repository.isAuthenticated, isTrue);
    });

    test('éxito sin usuario cargado no guarda sesión', () async {
      when(
        () => remote.registerWithEmailAndPassword(
          any(),
          any(),
          any(),
          any(),
          any(),
          any(),
        ),
      ).thenAnswer((_) async => 'uid-1');
      when(() => remote.loadCurrentUser()).thenAnswer((_) async => null);

      final result = await registrar();

      expect(result.isRight, isTrue);
      expect(repository.isAuthenticated, isFalse);
    });

    test('error del datasource → ServerFailure', () async {
      when(
        () => remote.registerWithEmailAndPassword(
          any(),
          any(),
          any(),
          any(),
          any(),
          any(),
        ),
      ).thenThrow(Exception('email-already-in-use'));

      final result = await registrar();

      expect(result.isLeft, isTrue);
    });
  });

  group('recoverPassword', () {
    test('devuelve el mensaje del datasource', () async {
      when(() => remote.recoverPassword('a@b.com'))
          .thenAnswer((_) async => 'enviado');

      final result = await repository.recoverPassword('a@b.com');

      expect(result.fold((_) => '', (m) => m), 'enviado');
    });
  });

  group('logout y sesión persistida', () {
    test('logout limpia token y usuario', () async {
      SharedPreferences.setMockInitialValues({
        'auth_token': 'uid-1',
        'auth_user': jsonEncode(user.toJson()),
      });
      prefs = await SharedPreferences.getInstance();
      repository = AuthRepositoryImpl(remote, prefs);
      when(() => remote.signOut()).thenAnswer((_) async {});

      expect(repository.isAuthenticated, isTrue);
      final result = await repository.logout();

      expect(result.isRight, isTrue);
      expect(repository.isAuthenticated, isFalse);
      expect(repository.currentUser, isNull);
    });

    test('logout con error devuelve falla', () async {
      when(() => remote.signOut()).thenThrow(Exception('net'));

      final result = await repository.logout();

      expect(
        result.fold((f) => f.message, (_) => ''),
        'Error al cerrar sesión',
      );
    });

    test('currentUser es null con prefs vacías', () {
      expect(repository.currentUser, isNull);
      expect(repository.isAuthenticated, isFalse);
    });
  });
}
