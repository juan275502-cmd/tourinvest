import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/presentation/pages/analista_reportes_page.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';
import 'package:tourinvest/features/analista/presentation/state/analista_notifier.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

class _FakeAnalistaRepository implements AnalistaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeEmpresaRepository implements EmpresaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoOpAnalistaNotifier extends AnalistaNotifier {
  _NoOpAnalistaNotifier() : super(_FakeAnalistaRepository());
  @override
  Future<void> cargarReportes() async {}
  @override
  Future<void> cargarIndicadores() async {}
}

class _NoOpEmpresaNotifier extends EmpresaNotifier {
  _NoOpEmpresaNotifier() : super(_FakeEmpresaRepository());
  @override
  Future<void> cargarEmpresas() async {}
}

final _state = AnalistaState(
  reportes: [
    Reporte(
      id: 'r1',
      titulo: 'Análisis sector turismo',
      descripcion: 'Resumen del reporte',
      nombreEmpresa: 'GHL Hoteles',
      autor: 'Analista 1',
      fechaGeneracion: DateTime(2026, 10, 1),
    ),
  ],
  indicador: IndicadorLiquidez(valor: 1.8),
);

void main() {
  testWidgets('AnalistaReportesPage renderiza reportes e indicadores', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analistaStateProvider.overrideWithValue(_state),
          analistaNotifierProvider.overrideWith(() => _NoOpAnalistaNotifier()),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
          authStateProvider.overrideWithValue(const AuthState()),
        ],
        child: const MaterialApp(home: AnalistaReportesPage(initialSection: 2)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reportes'), findsOneWidget);
    expect(find.text('Análisis sector turismo'), findsOneWidget);
    expect(find.text('GHL Hoteles'), findsOneWidget);
    expect(find.text('Analista 1'), findsOneWidget);
  });

  testWidgets('AnalistaReportesPage muestra reportes vacíos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analistaStateProvider.overrideWithValue(const AnalistaState()),
          analistaNotifierProvider.overrideWith(() => _NoOpAnalistaNotifier()),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
          authStateProvider.overrideWithValue(const AuthState()),
        ],
        child: const MaterialApp(home: AnalistaReportesPage(initialSection: 2)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sin reportes disponibles.'), findsOneWidget);
  });

  testWidgets('AnalistaReportesPage muestra indicadores vacíos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analistaStateProvider.overrideWithValue(const AnalistaState()),
          analistaNotifierProvider.overrideWith(() => _NoOpAnalistaNotifier()),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
          authStateProvider.overrideWithValue(const AuthState()),
        ],
        child: const MaterialApp(home: AnalistaReportesPage(initialSection: 1)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sin indicador disponible.'), findsOneWidget);
  });
}
