import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/authentication/presentation/pages/recover_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/register_page.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

void main() {
  testWidgets('RegisterPage renderiza los 7 campos y el botón', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWithValue(const AuthState())],
        child: const MaterialApp(home: RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Crear cuenta'), findsWidgets);
    expect(find.text('Nombres'), findsOneWidget);
    expect(find.text('Apellidos'), findsOneWidget);
    expect(find.text('Cédula / documento'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Fecha de nacimiento (AAAA-MM-DD)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Confirmar contraseña'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirmar contraseña'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Registrarse'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Registrarse'), findsWidgets);
  });

  testWidgets('RecoverPage renderiza campo y botón de envío', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWithValue(const AuthState())],
        child: const MaterialApp(home: RecoverPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recuperar contraseña'), findsWidgets);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Enviar instrucciones'), findsWidgets);
  });

  testWidgets('RecoverPage muestra el mensaje de éxito del servidor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWithValue(
            const AuthState(recoverMessage: 'Correo enviado'),
          ),
        ],
        child: const MaterialApp(home: RecoverPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Correo enviado'), findsOneWidget);
  });
}
