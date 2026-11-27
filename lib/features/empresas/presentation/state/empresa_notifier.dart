import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';

/// Estado del módulo empresas.
class EmpresaState {
  const EmpresaState({
    this.empresas = const [],
    this.empresaSeleccionada,
    this.isLoading = false,
    this.error,
  });

  final List<Empresa> empresas;
  final Empresa? empresaSeleccionada;
  final bool isLoading;
  final Failure? error;

  EmpresaState copyWith({
    List<Empresa>? empresas,
    Empresa? empresaSeleccionada,
    bool? isLoading,
    Failure? error,
    bool clearError = false,
  }) {
    return EmpresaState(
      empresas: empresas ?? this.empresas,
      empresaSeleccionada: empresaSeleccionada ?? this.empresaSeleccionada,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Notificador de estado de empresas.
class EmpresaNotifier extends Notifier<EmpresaState> {
  EmpresaNotifier(this._repository);

  final EmpresaRepository _repository;

  @override
  EmpresaState build() => EmpresaState();

  Future<void> cargarEmpresas() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getEmpresas();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (empresas) =>
          state = state.copyWith(isLoading: false, empresas: empresas),
    );
  }

  Future<void> cargarEmpresa(String id) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearError: true,
      empresaSeleccionada: null,
    );
    final result = await _repository.getEmpresa(id);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (empresa) => state = state.copyWith(
        isLoading: false,
        empresaSeleccionada: empresa,
      ),
    );
  }

  Future<void> crearEmpresa(Empresa empresa) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.crearEmpresa(empresa);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (created) => state = state.copyWith(
        isLoading: false,
        empresas: [...state.empresas, created],
      ),
    );
  }

  Future<void> actualizarEmpresa(Empresa empresa) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.actualizarEmpresa(empresa);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (updated) => state = state.copyWith(
        isLoading: false,
        empresas: state.empresas
            .map((item) => item.id == updated.id ? updated : item)
            .toList(),
      ),
    );
  }

  Future<void> eliminarEmpresa(String id, String simbolo) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.eliminarEmpresa(id, simbolo);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (_) => state = state.copyWith(
        isLoading: false,
        empresas: state.empresas.where((item) => item.id != id).toList(),
      ),
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final empresaNotifierProvider = NotifierProvider<EmpresaNotifier, EmpresaState>(
  () => EmpresaNotifier(InjectionContainer().getIt<EmpresaRepository>()),
);

final empresaStateProvider = Provider<EmpresaState>((ref) {
  return ref.watch(empresaNotifierProvider);
});
