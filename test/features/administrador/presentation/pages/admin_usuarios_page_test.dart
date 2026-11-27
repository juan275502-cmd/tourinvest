import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/features/administrador/presentation/pages/admin_usuarios_page.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await InjectionContainer().init();
  });

  testWidgets('AdminUsuariosPage renderiza la cabecera y opciones', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AdminUsuariosPage())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Panel de Administración'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
