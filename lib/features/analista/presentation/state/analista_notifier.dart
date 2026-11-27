import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';

/// Estado del módulo analista.
class AnalistaState {
  const AnalistaState({
    this.reportes = const [],
    this.indicador,
    this.isLoading = false,
    this.error,
    this.crearReporteMessage,
  });

  final List<Reporte> reportes;
  final IndicadorLiquidez? indicador;
  final bool isLoading;
  final Failure? error;
  final String? crearReporteMessage;

  AnalistaState copyWith({
    List<Reporte>? reportes,
    IndicadorLiquidez? indicador,
    bool? isLoading,
    Failure? error,
    String? crearReporteMessage,
  }) {
    return AnalistaState(
      reportes: reportes ?? this.reportes,
      indicador: indicador ?? this.indicador,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      crearReporteMessage: crearReporteMessage ?? this.crearReporteMessage,
    );
  }
}

/// Notificador de estado del analista.
class AnalistaNotifier extends Notifier<AnalistaState> {
  AnalistaNotifier(this._repository);

  final AnalistaRepository _repository;

  @override
  AnalistaState build() => AnalistaState();

  Future<void> cargarReportes() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getReportes();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (reportes) =>
          state = state.copyWith(isLoading: false, reportes: reportes),
    );
  }

  Future<void> cargarIndicadores() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getIndicadoresLiquidez();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (indicador) =>
          state = state.copyWith(isLoading: false, indicador: indicador),
    );
  }

  Future<void> calcularLiquidez({
    required double activoCorriente,
    required double pasivoCorriente,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.calcularLiquidez(
      activoCorriente: activoCorriente,
      pasivoCorriente: pasivoCorriente,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (indicador) =>
          state = state.copyWith(isLoading: false, indicador: indicador),
    );
  }

  Future<void> crearReporte({
    required String idEmpresa,
    required String titulo,
    required String descripcion,
  }) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      crearReporteMessage: null,
    );
    final result = await _repository.crearReporte(
      idEmpresa: idEmpresa,
      titulo: titulo,
      descripcion: descripcion,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (reporte) => state = state.copyWith(
        isLoading: false,
        crearReporteMessage: 'Reporte creado correctamente.',
        reportes: [...state.reportes, reporte],
      ),
    );
  }

  void clearError() {
    state = state.copyWith(error: null, crearReporteMessage: null);
  }
}

final analistaNotifierProvider =
    NotifierProvider<AnalistaNotifier, AnalistaState>(
      () => AnalistaNotifier(InjectionContainer().getIt<AnalistaRepository>()),
    );

final analistaStateProvider = Provider<AnalistaState>((ref) {
  return ref.watch(analistaNotifierProvider);
});
