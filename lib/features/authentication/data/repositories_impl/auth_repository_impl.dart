import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart'
    as app_user;
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';

/// Implementación del repositorio de autenticación.
/// Orquesta el datasource remoto (Firebase Auth) y el almacenamiento local del token.
/// Traduce excepciones de red a [Failure] tipadas para que la UI no use try/catch.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._prefs);

  final AuthRemoteDatasource _remote;
  final SharedPreferences _prefs;

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  @override
  Future<Either<Failure, app_user.User>> login(
    String email,
    String password,
  ) async {
    try {
      await _remote.signInWithEmailAndPassword(email, password);
      final user = await _remote.loadCurrentUser() ?? _remote.currentUser!;
      await _saveSession(user.id, user);
      return Either.right(user);
    } on StateError catch (e) {
      return Either.left(UnauthorizedFailure(message: e.message.toString()));
    } catch (e) {
      return Either.left(ServerFailure(message: e.toString()));
    }
  }

  /// Inicia sesión con Google.
  @override
  Future<Either<Failure, app_user.User>> loginWithGoogle() async {
    try {
      final user = await _remote.signInWithGoogle();
      // user puede ser null si el usuario cancela el login
      if (user == null) {
        return Either.left(
          ServerFailure(message: 'Login cancelado por el usuario'),
        );
      }
      await _saveSession(user.id, user);
      return Either.right(user);
    } on FirebaseAuthException catch (e) {
      return Either.left(ServerFailure(message: _formatFirebaseError(e)));
    } on GoogleSignInException catch (e) {
      final message = e.code == GoogleSignInExceptionCode.canceled
          ? 'Google no completó el inicio. Si seleccionaste una cuenta y no cancelaste, revisa el SHA-1 y el package name de Android en Firebase.'
          : 'No se pudo iniciar sesión con Google: $e';
      return Either.left(ServerFailure(message: message));
    } catch (e) {
      return Either.left(ServerFailure(message: e.toString()));
    }
  }

  /// Formatea errores de FirebaseAuthException para display en la UI
  String _formatFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'Ya existe una cuenta con diferentes credenciales';
      case 'invalid-credential':
        return 'Credenciales inválidas';
      case 'operation-not-allowed':
        return 'Operación no permitida';
      case 'user-disabled':
        return 'Usuario deshabilitado';
      default:
        return e.message ?? 'Error desconocido en la autenticación';
    }
  }

  @override
  Future<Either<Failure, void>> register({
    required String nombre1,
    required String apellido1,
    required String cedula,
    required String email,
    required String fechaNacimiento,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      await _remote.registerWithEmailAndPassword(
        email,
        password,
        nombre1,
        apellido1,
        cedula,
        fechaNacimiento,
      );
      final user = await _remote.loadCurrentUser();
      if (user != null) await _saveSession(user.id, user);
      return Either.right(null);
    } catch (e) {
      return Either.left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> recoverPassword(String email) async {
    try {
      final mensaje = await _remote.recoverPassword(email);
      return Either.right(mensaje);
    } catch (e) {
      return Either.left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _remote.signOut();
      await _clearSession();
      return Either.right(null);
    } catch (_) {
      return Either.left(ServerFailure(message: 'Error al cerrar sesión'));
    }
  }

  @override
  app_user.User? get currentUser {
    final json = _prefs.getString(_userKey);
    if (json == null || json.isEmpty) return null;
    return app_user.User.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  bool get isAuthenticated {
    final token = _prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<void> _saveSession(String token, app_user.User user) async {
    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> _clearSession() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
  }
}
