import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';
import 'package:tourinvest/features/authentication/domain/usecases/usecases.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class FakeUser extends Fake implements User {}

void main() {
  late MockAuthRepository repository;
  late LoginUseCase loginUseCase;
  late RegisterUseCase registerUseCase;
  late RecoverPasswordUseCase recoverPasswordUseCase;

  const user = User(
    id: 'juan@tourinvest.com',
    nombre1: 'Juan',
    correo: 'juan@tourinvest.com',
    rol: 'Inversionista',
    token: 'jwt-token',
  );

  setUpAll(() {
    registerFallbackValue(user);
  });

  setUp(() {
    repository = MockAuthRepository();
    loginUseCase = LoginUseCase(repository);
    registerUseCase = RegisterUseCase(repository);
    recoverPasswordUseCase = RecoverPasswordUseCase(repository);
  });

  group('LoginUseCase', () {
    test('delega en el repositorio y devuelve el usuario', () async {
      when(() => repository.login(any(), any()))
          .thenAnswer((_) async => Either.right(user));

      final result = await loginUseCase(
        'juan@tourinvest.com',
        'TourInvest2026*!',
      );

      expect(result.isRight, isTrue);
      expect(result.fold((_) => null, (u) => u.correo), 'juan@tourinvest.com');
      verify(() => repository.login('juan@tourinvest.com', 'TourInvest2026*!'))
          .called(1);
    });

    test('propaga la falla del repositorio', () async {
      when(() => repository.login(any(), any())).thenAnswer(
        (_) async =>
            Either.left(UnauthorizedFailure(message: 'Credenciales inválidas')),
      );

      final result = await loginUseCase('x@y.com', 'bad');

      expect(result.isLeft, isTrue);
      expect(
        result.fold((f) => f.message, (_) => ''),
        'Credenciales inválidas',
      );
    });
  });

  group('RegisterUseCase', () {
    test('delega todos los campos al repositorio', () async {
      when(
        () => repository.register(
          nombre1: any(named: 'nombre1'),
          apellido1: any(named: 'apellido1'),
          cedula: any(named: 'cedula'),
          email: any(named: 'email'),
          fechaNacimiento: any(named: 'fechaNacimiento'),
          password: any(named: 'password'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      ).thenAnswer((_) async => Either.right(null));

      final result = await registerUseCase(
        nombre1: 'Juan',
        apellido1: 'Pérez',
        cedula: '1234567890',
        email: 'juan@tourinvest.com',
        fechaNacimiento: '1990-05-10',
        password: 'TourInvest2026*!',
        confirmPassword: 'TourInvest2026*!',
      );

      expect(result.isRight, isTrue);
      verify(
        () => repository.register(
          nombre1: 'Juan',
          apellido1: 'Pérez',
          cedula: '1234567890',
          email: 'juan@tourinvest.com',
          fechaNacimiento: '1990-05-10',
          password: 'TourInvest2026*!',
          confirmPassword: 'TourInvest2026*!',
        ),
      ).called(1);
    });
  });

  group('RecoverPasswordUseCase', () {
    test('devuelve el mensaje del servidor', () async {
      when(
        () => repository.recoverPassword(any()),
      ).thenAnswer((_) async => Either.right('Correo de recuperación enviado'));

      final result = await recoverPasswordUseCase('juan@tourinvest.com');

      expect(result.isRight, isTrue);
      expect(
        result.fold((_) => '', (m) => m),
        'Correo de recuperación enviado',
      );
    });
  });
}
