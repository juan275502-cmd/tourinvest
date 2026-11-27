import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';
import 'package:tourinvest/features/administrador/data/datasources/admin_usuario_remote_datasource.dart';
import 'package:tourinvest/features/administrador/data/repositories_impl/admin_usuario_repository_impl.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';

class MockAdminUsuarioRemoteDatasource extends Mock
    implements AdminUsuarioRemoteDatasource {}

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
  setUpAll(() {
    registerFallbackValue(const AppUserFake());
  });
  late MockAdminUsuarioRemoteDatasource remote;
  late AdminUsuarioRepositoryImpl repository;

  const dto = AppUser(
    id: 'u1',
    nombre: 'Marlen',
    correo: 'marlen@tourinvest.com',
    rol: 'Analista',
    estado: 'Activo',
  );

  setUp(() {
    remote = MockAdminUsuarioRemoteDatasource();
    repository = AdminUsuarioRepositoryImpl(remote);
  });

  RequestOptions requestOptions() => RequestOptions(path: '/admin/usuarios');

  test('getUsuarios convierte DTOs a entidades', () async {
    when(() => remote.getUsuarios()).thenAnswer((_) async => const [dto]);

    final result = await repository.getUsuarios();

    final user = result.fold((_) => null, (l) => l.single);
    expect(user?.correo, 'marlen@tourinvest.com');
    expect(user?.activo, isTrue);
  });

  test('suspenderUsuario retorna Right con usuario', () async {
    when(() => remote.suspenderUsuario('u1')).thenAnswer((_) async => dto);

    final result = await repository.suspenderUsuario('u1');

    expect(result.isRight, isTrue);
    expect(result.fold((_) => null, (u) => u.estado), 'Activo');
    verify(() => remote.suspenderUsuario('u1')).called(1);
  });

  test('activarUsuario retorna Right con usuario', () async {
    when(() => remote.activarUsuario('u2')).thenAnswer((_) async => dto);

    final result = await repository.activarUsuario('u2');

    expect(result.isRight, isTrue);
  });

  test('crearUsuario retorna Right con usuario', () async {
    when(() => remote.crearUsuario(any(), any())).thenAnswer((_) async => dto);

    final result = await repository.crearUsuario(dto, 'Temporal123!');

    expect(result.isRight, isTrue);
  });

  test('eliminarUsuario retorna Right', () async {
    when(() => remote.eliminarUsuario('u1'))
        .thenAnswer((_) async => Either.right(null));

    final result = await repository.eliminarUsuario('u1');

    expect(result.isRight, isTrue);
  });

  test('403 devuelve UnauthorizedFailure', () async {
    when(() => remote.getUsuarios()).thenThrow(
      DioException(
        type: DioExceptionType.badResponse,
        requestOptions: requestOptions(),
        response: Response(
          requestOptions: requestOptions(),
          statusCode: 403,
          data: {'mensaje': 'Solo administradores'},
        ),
      ),
    );

    final result = await repository.getUsuarios();

    result.fold((f) {
      expect(f, isA<UnauthorizedFailure>());
      expect(f.statusCode, 403);
    }, (_) => fail('esperaba falla'));
  });
}
