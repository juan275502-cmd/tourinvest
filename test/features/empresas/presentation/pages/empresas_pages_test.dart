import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/presentation/pages/empresas_pages.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';

class _FakeEmpresaRepository implements EmpresaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoOpEmpresaNotifier extends EmpresaNotifier {
  _NoOpEmpresaNotifier() : super(_FakeEmpresaRepository());
  @override
  Future<void> cargarEmpresas() async {}
  @override
  Future<void> cargarEmpresa(String id) async {}
}


const _empresas = [
  Empresa(
    id: 'e1',
    nombre: 'GHL Hoteles',
    simbolo: 'GHL',
    sector: 'Turismo',
    pais: 'Colombia',
    precio: 3500,
    variacionPorcentual: 2.5,
  ),
];

void main() {
  testWidgets('EmpresasListPage renderiza el listado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          empresaStateProvider.overrideWithValue(
            const EmpresaState(empresas: _empresas),
          ),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
        ],
        child: const MaterialApp(home: EmpresasListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Empresas'), findsOneWidget);
    expect(find.text('GHL Hoteles'), findsOneWidget);
    expect(find.text('GHL · Turismo'), findsOneWidget);
    expect(find.text('\$3500.00'), findsOneWidget);
  });

  testWidgets('EmpresasListPage muestra estado vacío', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
        ],
        child: const MaterialApp(home: EmpresasListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin empresas disponibles.'), findsOneWidget);
  });

  testWidgets('EmpresaDetallePage muestra el detalle seleccionado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          empresaStateProvider.overrideWithValue(
            EmpresaState(empresaSeleccionada: _empresas[0]),
          ),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
        ],
        child: const MaterialApp(home: EmpresaDetallePage(id: 'e1')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detalle empresa'), findsOneWidget);
    expect(find.text('GHL Hoteles'), findsOneWidget);
    expect(find.text('Precio de referencia'), findsOneWidget);
    expect(find.text('\$3500.00'), findsOneWidget);
    expect(find.text('Variación: 2.50%'), findsOneWidget);
  });
}
