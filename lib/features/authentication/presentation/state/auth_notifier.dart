import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/di/injection_container.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart'
    as app_user;
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.recoverMessage,
  });

  final app_user.User? user;
  final bool isLoading;
  final Failure? error;
  final String? recoverMessage;

  String? get rol => user?.rol;
  bool get isAuthenticated => user != null;
  bool get canVerifyRoles => user?.canVerifyRoles ?? false;

  AuthState copyWith({
    app_user.User? user,
    bool? isLoading,
    Failure? error,
    bool clearError = false,
    String? recoverMessage,
    bool clearRecoverMessage = false,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      recoverMessage: clearRecoverMessage
          ? null
          : (recoverMessage ?? this.recoverMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  AuthNotifier(this._authRepository);

  final AuthRepository _authRepository;

  @override
  AuthState build() {
    // Inicializar con el usuario actual del repositorio (persistente)
    final existing = _authRepository.currentUser;
    if (existing != null && _authRepository.isAuthenticated) {
      return AuthState(user: existing);
    }
    return AuthState();
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authRepository.login(email.trim(), password);
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure),
        (user) => state = state.copyWith(
          isLoading: false,
          user: user,
          clearError: true,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ServerFailure(message: e.toString()),
      );
    }
  }

  /// Inicia sesión con Google.
  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authRepository.loginWithGoogle();
      result.fold(
        (failure) => state = state.copyWith(isLoading: false, error: failure),
        (user) => state = state.copyWith(
          isLoading: false,
          user: user,
          clearError: true,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ServerFailure(message: e.toString()),
      );
    }
  }

  Future<void> register({
    required String nombre1,
    required String apellido1,
    required String cedula,
    required String email,
    required String fechaNacimiento,
    required String password,
    required String confirmPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.register(
      nombre1: nombre1,
      apellido1: apellido1,
      cedula: cedula,
      email: email,
      fechaNacimiento: fechaNacimiento,
      password: password,
      confirmPassword: confirmPassword,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (_) => state = state.copyWith(
        isLoading: false,
        user: _authRepository.currentUser,
        clearError: true,
      ),
    );
  }

  Future<void> recoverPassword(String email) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearRecoverMessage: true,
    );
    final result = await _authRepository.recoverPassword(email.trim());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure),
      (mensaje) => state = state.copyWith(
        isLoading: false,
        clearError: true,
        recoverMessage: mensaje,
      ),
    );
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (_) {}
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  () => AuthNotifier(InjectionContainer().getIt<AuthRepository>()),
);

final authStateProvider = Provider<AuthState>((ref) {
  return ref.watch(authNotifierProvider);
});
