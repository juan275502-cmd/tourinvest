import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';
import 'package:tourinvest/features/administrador/presentation/pages/admin_usuarios_page.dart';
import 'package:tourinvest/features/administrador/presentation/state/admin_notifier.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

class _FakeAdminRepository implements AdminUsuarioRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeEmpresaRepository implements EmpresaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoOpAdminNotifier extends AdminNotifier {
  _NoOpAdminNotifier() : super(_FakeAdminRepository());
  @override
  Future<void> cargarUsuarios() async {}
}

class _NoOpEmpresaNotifier extends EmpresaNotifier {
  _NoOpEmpresaNotifier() : super(_FakeEmpresaRepository());
  @override
  Future<void> cargarEmpresas() async {}
}

void main() {
  testWidgets('AdminUsuariosPage renderiza la cabecera y opciones', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminStateProvider.overrideWithValue(const AdminState()),
          adminNotifierProvider.overrideWith(() => _NoOpAdminNotifier()),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
          authStateProvider.overrideWithValue(const AuthState()),
        ],
        child: const MaterialApp(home: AdminUsuariosPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gestión, acceso y trazabilidad'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
