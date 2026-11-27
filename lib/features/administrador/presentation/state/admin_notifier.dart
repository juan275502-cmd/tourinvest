import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';

class AdminState {
  const AdminState({
    this.usuarios = const [],
    this.isLoading = false,
    this.error,
    this.actionMessage,
  });

  final List<AppUser> usuarios;
  final bool isLoading;
  final Failure? error;
  final String? actionMessage;

  AdminState copyWith({
    List<AppUser>? usuarios,
    bool? isLoading,
    Failure? error,
    String? actionMessage,
    bool clearError = false,
    bool clearActionMessage = false,
  }) {
    return AdminState(
      usuarios: usuarios ?? this.usuarios,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }
}

class AdminNotifier extends Notifier<AdminState> {
  AdminNotifier(this._repository);

  final AdminUsuarioRepository _repository;

  @override
  AdminState build() => const AdminState();

  Future<void> cargarUsuarios() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.getUsuarios();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (usuarios) =>
          state = state.copyWith(isLoading: false, usuarios: usuarios),
    );
  }

  Future<void> suspenderUsuario(String id) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearActionMessage: true,
    );
    final result = await _repository.suspenderUsuario(id);
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (usuario) {
        final updatedUsuarios = <AppUser>[];
        for (final u in state.usuarios) {
          if (u.id == id) {
            updatedUsuarios.add(
              AppUser(
                id: u.id,
                nombre: u.nombre,
                correo: u.correo,
                rol: u.rol,
                estado: 'Suspendido',
              ),
            );
          } else {
            updatedUsuarios.add(u);
          }
        }
        return state.copyWith(
          isLoading: false,
          actionMessage: 'Usuario suspendido.',
          usuarios: updatedUsuarios,
        );
      },
    );
  }

  Future<void> activarUsuario(String id) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearActionMessage: true,
    );
    final result = await _repository.activarUsuario(id);
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (usuario) {
        final updatedUsuarios = <AppUser>[];
        for (final u in state.usuarios) {
          if (u.id == id) {
            updatedUsuarios.add(
              AppUser(
                id: u.id,
                nombre: u.nombre,
                correo: u.correo,
                rol: u.rol,
                estado: 'Activo',
              ),
            );
          } else {
            updatedUsuarios.add(u);
          }
        }
        return state.copyWith(
          isLoading: false,
          actionMessage: 'Usuario activado.',
          usuarios: updatedUsuarios,
        );
      },
    );
  }

  Future<void> crearUsuario(AppUser request, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.crearUsuario(request, password);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (usuario) => state = state.copyWith(
        isLoading: false,
        usuarios: [...state.usuarios, usuario],
        actionMessage: 'Usuario creado.',
      ),
    );
  }

  Future<void> actualizarUsuario(String id, AppUser request) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.actualizarUsuario(id, request);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (usuario) {
        final updated = state.usuarios
            .map((u) => u.id == id ? usuario : u)
            .toList();
        state = state.copyWith(
          isLoading: false,
          usuarios: updated,
          actionMessage: 'Usuario actualizado.',
        );
      },
    );
  }

  Future<void> eliminarUsuario(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.eliminarUsuario(id);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (_) => state = state.copyWith(
        isLoading: false,
        usuarios: state.usuarios.where((u) => u.id != id).toList(),
        actionMessage: 'Usuario eliminado.',
      ),
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true, clearActionMessage: true);
  }
}

final adminNotifierProvider = NotifierProvider<AdminNotifier, AdminState>(
  () => AdminNotifier(InjectionContainer().getIt<AdminUsuarioRepository>()),
);

final adminStateProvider = Provider<AdminState>((ref) {
  return ref.watch(adminNotifierProvider);
});
