import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

/// Estado del módulo inversionista.
class InversionistaState {
  const InversionistaState({
    this.resumen,
    this.portafolio = const [],
    this.alertas = const [],
    this.isLoading = false,
    this.error,
    this.cancelMessage,
  });

  final PortfolioSummary? resumen;
  final List<Position> portafolio;
  final List<Alert> alertas;
  final bool isLoading;
  final Failure? error;
  final String? cancelMessage;

  InversionistaState copyWith({
    PortfolioSummary? resumen,
    List<Position>? portafolio,
    List<Alert>? alertas,
    bool? isLoading,
    Failure? error,
    String? cancelMessage,
  }) {
    return InversionistaState(
      resumen: resumen ?? this.resumen,
      portafolio: portafolio ?? this.portafolio,
      alertas: alertas ?? this.alertas,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      cancelMessage: cancelMessage ?? this.cancelMessage,
    );
  }
}

/// Notificador de estado del inversionista.
class InversionistaNotifier extends Notifier<InversionistaState> {
  InversionistaNotifier(this._repository);

  final InversionistaRepository _repository;

  @override
  InversionistaState build() => const InversionistaState();

  Future<void> cargarResumen() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getResumen();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (resumen) => state = state.copyWith(isLoading: false, resumen: resumen),
    );
  }

  Future<void> cargarPortafolio() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getPortafolio();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (portafolio) =>
          state = state.copyWith(isLoading: false, portafolio: portafolio),
    );
  }

  Future<void> invertir(Empresa empresa, int cantidad) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.invertir(empresa, cantidad);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (position) {
        final positions = [
          ...state.portafolio.where((p) => p.simbolo != position.simbolo),
          position,
        ];
        state = state.copyWith(isLoading: false, portafolio: positions);
      },
    );
  }

  Future<void> cargarAlertas() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getAlertas();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (alertas) => state = state.copyWith(isLoading: false, alertas: alertas),
    );
  }

  Future<void> crearAlerta({
    required String idAccion,
    required String simbolo,
    required double precioObjetivo,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.crearAlerta(
      idAccion,
      simbolo,
      precioObjetivo,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (alerta) => state = state.copyWith(
        isLoading: false,
        alertas: [...state.alertas, alerta],
      ),
    );
  }

  Future<void> cancelarAlerta(String id) async {
    state = state.copyWith(isLoading: true, error: null, cancelMessage: null);
    final result = await _repository.cancelarAlerta(id);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (mensaje) => state = state.copyWith(
        isLoading: false,
        cancelMessage: mensaje,
        alertas: state.alertas
            .map(
              (a) => a.id == id
                  ? Alert(
                      id: a.id,
                      empresa: a.empresa,
                      simbolo: a.simbolo,
                      tipo: 'Cancelada',
                      precioObjetivo: a.precioObjetivo,
                      activa: false,
                    )
                  : a,
            )
            .toList(),
      ),
    );
  }

  void clearError() {
    state = state.copyWith(error: null, cancelMessage: null);
  }
}

final inversionistaNotifierProvider =
    NotifierProvider<InversionistaNotifier, InversionistaState>(
      () => InversionistaNotifier(
        InjectionContainer().getIt<InversionistaRepository>(),
      ),
    );

final inversionistaStateProvider = Provider<InversionistaState>((ref) {
  return ref.watch(inversionistaNotifierProvider);
});
