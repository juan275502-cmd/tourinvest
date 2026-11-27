import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/presentation/pages/analista_reportes_page.dart';
import 'package:tourinvest/features/analista/presentation/state/analista_notifier.dart';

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
        overrides: [analistaStateProvider.overrideWithValue(_state)],
        child: const MaterialApp(home: AnalistaReportesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reportes y Liquidez'), findsOneWidget);
    expect(find.text('Reportes'), findsOneWidget);
    expect(find.text('Análisis sector turismo'), findsOneWidget);
    expect(find.text('GHL Hoteles'), findsOneWidget);
    expect(find.text('Analista 1'), findsOneWidget);
    expect(find.text('Indicador de liquidez'), findsOneWidget);
    expect(find.text('Liquidez corriente'), findsOneWidget);
    expect(find.text('1.80 veces'), findsOneWidget);
  });

  testWidgets('AnalistaReportesPage muestra estados vacíos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analistaStateProvider.overrideWithValue(const AnalistaState()),
        ],
        child: const MaterialApp(home: AnalistaReportesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin reportes disponibles.'), findsOneWidget);
    expect(find.text('Sin indicador disponible.'), findsOneWidget);
  });
}
