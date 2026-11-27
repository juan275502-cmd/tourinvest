import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';
import 'package:tourinvest/features/authentication/presentation/pages/login_page.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/router.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, User>> login(String email, String password) async =>
      Either.right(
        const User(
          id: 'u1',
          nombre1: 'Usuario',
          correo: 'juan@tourinvest.com',
          rol: 'Inversionista',
          token: 'tok',
          isLocal: false,
        ),
      );

  @override
  Future<Either<Failure, void>> register({
    required String nombre1,
    required String apellido1,
    required String cedula,
    required String email,
    required String fechaNacimiento,
    required String password,
    required String confirmPassword,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, String>> recoverPassword(String email) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, User>> loginWithGoogle() async => Either.right(
    const User(
      id: 'google-uid-123',
      nombre1: 'Usuario Google',
      correo: 'google@test.com',
      rol: 'Inversionista',
      token: 'google-token-test',
      isLocal: true,
    ),
  );

  @override
  Future<Either<Failure, void>> logout() async => Either.right(null);

  @override
  User? get currentUser => null;

  @override
  bool get isAuthenticated => false;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await InjectionContainer().init();
  });

  testWidgets('LoginPage renderiza campos y botón de ingreso', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository();
    // Explicitly type the notifier to help with type inference
    final AuthNotifier notifier = AuthNotifier(repo);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authNotifierProvider.overrideWith(() => notifier)],
        child: const MaterialApp(home: LoginPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsWidgets);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
  });

  testWidgets('LoginPage navega a la pantalla del rol tras iniciar sesion', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository();
    final AuthNotifier notifier = AuthNotifier(repo);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authNotifierProvider.overrideWith(() => notifier)],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // La app arranca en /login porque no hay sesion.
    expect(router.routeInformationProvider.value.uri.path, '/login');

    // El usuario del repositorio simulado es INVERSIONISTA.
    await notifier.login('juan@tourinvest.com', '123456');
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/inversionista');
  });
}
