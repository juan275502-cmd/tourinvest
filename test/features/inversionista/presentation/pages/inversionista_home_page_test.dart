import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/inversionista/presentation/pages/inversionista_home_page.dart';
import 'package:tourinvest/features/inversionista/presentation/state/inversionista_notifier.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

class _NoOpInversionistaNotifier extends InversionistaNotifier {
  _NoOpInversionistaNotifier() : super(_FakeRepo() as InversionistaRepository);
  @override
  Future<void> cargarResumen() async {}
  @override
  Future<void> cargarPortafolio() async {}
  @override
  Future<void> cargarAlertas() async {}
  @override
  Future<void> cancelarAlerta(String id) async {}
}

class _FakeRepo implements InversionistaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoOpEmpresaNotifier extends EmpresaNotifier {
  _NoOpEmpresaNotifier() : super(_FakeEmpresaRepo());
  @override
  Future<void> cargarEmpresas() async {}
  @override
  Future<void> cargarEmpresa(String id) async {}
}

class _FakeEmpresaRepo implements EmpresaRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const _state = InversionistaState(
  resumen: PortfolioSummary(
    nombreUsuario: 'Juan Perez',
    valorTotal: 1100,
    totalInvertido: 1000,
    rendimientoTotalPorcentual: 10,
    posiciones: [],
    alertasActivas: [],
  ),
  portafolio: [
    Position(
      nombreEmpresa: 'GHL Hoteles',
      simbolo: 'GHL',
      cantidad: 10,
      precioCompra: 100,
      precioActual: 110,
      valorActual: 110,
    ),
  ],
  alertas: [
    Alert(
      id: '1',
      empresa: 'GHL Hoteles',
      simbolo: 'GHL',
      tipo: 'Activa',
      precioObjetivo: 120,
      activa: true,
    ),
  ],
);

void main() {
  testWidgets('InversionistaHomePage renderiza Mi Portafolio', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inversionistaStateProvider.overrideWithValue(_state),
          authStateProvider.overrideWithValue(const AuthState()),
          inversionistaNotifierProvider.overrideWith(
            () => _NoOpInversionistaNotifier(),
          ),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
        ],
        child: const MaterialApp(home: InversionistaHomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mi Portafolio'), findsOneWidget);
  });

  testWidgets('InversionistaHomePage muestra estados vacios', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inversionistaStateProvider.overrideWithValue(
            const InversionistaState(),
          ),
          authStateProvider.overrideWithValue(const AuthState()),
          inversionistaNotifierProvider.overrideWith(
            () => _NoOpInversionistaNotifier(),
          ),
          empresaStateProvider.overrideWithValue(const EmpresaState()),
          empresaNotifierProvider.overrideWith(() => _NoOpEmpresaNotifier()),
        ],
        child: const MaterialApp(home: InversionistaHomePage()),
      ),
    );
    await tester.pumpAndSettle();
  });
}
