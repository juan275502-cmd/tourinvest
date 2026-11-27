import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';

/// Mock del datasource remoto de autenticación para pruebas.
class MockAuthRemoteDatasource extends Mock implements AuthRemoteDatasource {
  User? _currentUser;

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> get authStateChanges => Stream.value(_currentUser);

  @override
  Future<String> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    _currentUser = User(
      id: 'test-uid',
      nombre1: 'Test User',
      correo: email,
      rol: 'Inversionista',
      token: 'test-token',
      isLocal: false,
    );
    return _currentUser!.id;
  }

  @override
  Future<String> registerWithEmailAndPassword(
    String email,
    String password,
    String nombre1,
    String apellido1,
    String cedula,
    String fechaNacimiento,
  ) async {
    _currentUser = User(
      id: 'new-uid',
      nombre1: nombre1,
      correo: email,
      rol: 'Inversionista',
      token: 'test-token',
      isLocal: false,
    );
    return _currentUser!.id;
  }

  @override
  Future<String> recoverPassword(String email) async {
    return 'Recovery email sent to $email';
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
