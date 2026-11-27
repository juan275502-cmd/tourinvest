import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';
import 'package:tourinvest/features/administrador/domain/usecases/admin_usuario_usecases.dart';

class MockAdminUsuarioRepository extends Mock
    implements AdminUsuarioRepository {}

class AppUserFake implements AppUser {
  const AppUserFake()
    : id = 'fake-id',
      nombre = 'Fake',
      correo = 'fake@test.com',
      rol = 'Analista',
      estado = 'Activo',
      apellido = '',
      cedula = '',
      fechaNacimiento = '';

  @override
  final String id;
  @override
  final String nombre;
  @override
  final String correo;
  @override
  final String rol;
  @override
  final String estado;
  @override
  final String apellido;
  @override
  final String cedula;
  @override
  final String fechaNacimiento;

  @override
  bool get activo => estado.toLowerCase() == 'activo';

  @override
  Map<String, dynamic> toDto() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'rol': rol,
    'estado': estado,
  };

  @override
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'rol': rol,
    'estado': estado,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AppUserFake;

  @override
  int get hashCode => id.hashCode;
}

void main() {
  setUp(() {
    registerFallbackValue(const AppUserFake());
  });
  late MockAdminUsuarioRepository repository;

  const usuario = AppUser(
    id: 'u1',
    nombre: 'Marlen',
    correo: 'marlen@tourinvest.com',
    rol: 'Analista',
    estado: 'Activo',
  );

  setUp(() {
    repository = MockAdminUsuarioRepository();
  });

  test('GetUsuariosUseCase devuelve el listado', () async {
    when(() => repository.getUsuarios())
        .thenAnswer((_) async => Either.right([usuario]));

    final result = await GetUsuariosUseCase(repository)();

    expect(result.fold((_) => [], (l) => l), hasLength(1));
    verify(() => repository.getUsuarios()).called(1);
  });

  test('SuspenderUsuarioUseCase delega por id y verifica llamada', () async {
    when(() => repository.suspenderUsuario('u1'))
        .thenAnswer((_) async => Either.right(usuario));

    final result = await SuspenderUsuarioUseCase(repository)('u1');

    expect(result.isRight, isTrue);
    verify(() => repository.suspenderUsuario('u1')).called(1);
  });

  test('ActivarUsuarioUseCase delega por id', () async {
    when(() => repository.activarUsuario('u1'))
        .thenAnswer((_) async => Either.right(usuario));

    final result = await ActivarUsuarioUseCase(repository)('u1');

    expect(result.isRight, isTrue);
    verify(() => repository.activarUsuario('u1')).called(1);
  });

  test('CrearUsuarioUseCase delega el request', () async {
    when(() => repository.crearUsuario(any(), any()))
        .thenAnswer((_) async => Either.right(usuario));

    final result = await CrearUsuarioUseCase(repository)(
      usuario,
      'Temporal123!',
    );

    expect(result.isRight, isTrue);
    verify(() => repository.crearUsuario(usuario, 'Temporal123!')).called(1);
  });

  test('ActualizarUsuarioUseCase delega id y request', () async {
    when(() => repository.actualizarUsuario(any(), any()))
        .thenAnswer((_) async => Either.right(usuario));

    final result = await ActualizarUsuarioUseCase(repository)('u1', usuario);

    expect(result.isRight, isTrue);
    verify(() => repository.actualizarUsuario('u1', usuario)).called(1);
  });

  test('EliminarUsuarioUseCase delega por id', () async {
    when(() => repository.eliminarUsuario('u1'))
        .thenAnswer((_) async => Either.right(null));

    final result = await EliminarUsuarioUseCase(repository)('u1');

    expect(result.isRight, isTrue);
    verify(() => repository.eliminarUsuario('u1')).called(1);
  });

  test('propaga falla de autorización del repositorio', () async {
    when(() => repository.getUsuarios()).thenAnswer(
      (_) async =>
          Either.left(UnauthorizedFailure(message: 'Solo administradores')),
    );

    final result = await GetUsuariosUseCase(repository)();
    expect(result.isLeft, isTrue);
  });
}
