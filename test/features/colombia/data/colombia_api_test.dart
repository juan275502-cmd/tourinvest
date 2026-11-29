//test/features/colombia/data/colombia_api_test.dart

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tourinvest/features/colombia/data/colombia_api.dart';

class MockDio extends Mock implements Dio {}

Response<Object?> _ok(Object? data) => Response<Object?>(
  requestOptions: RequestOptions(path: ''),
  data: data,
);

void main() {
  late MockDio dio;
  late ColombiaApi api;

  setUp(() {
    ColombiaApi.resetCache();
    dio = MockDio();
    api = ColombiaApi(dio: dio);
  });

  test('departments: castea cada ítem Map y descarta no-Map', () async {
    when(() => dio.get<Object?>('/Department')).thenAnswer(
      (_) async => _ok([
        {'id': 1, 'name': 'Antioquia'},
        'basura',
        {'id': 2, 'name': 'Bolívar'},
      ]),
    );

    final result = await api.departments();

    expect(result, hasLength(2));
    expect(result.first['name'], 'Antioquia');
  });

  test('respuesta que no es lista devuelve vacío', () async {
    when(() => dio.get<Object?>('/Department'))
        .thenAnswer((_) async => _ok({'error': 'x'}));

    expect(await api.departments(), isEmpty);
  });

  test('departments se cachea: un solo request', () async {
    when(() => dio.get<Object?>('/Department')).thenAnswer(
      (_) async => _ok([
        {'id': 1},
      ]),
    );

    await api.departments();
    await api.departments();

    verify(() => dio.get<Object?>('/Department')).called(1);
  });

  test('error limpia la caché y permite reintentar', () async {
    when(() => dio.get<Object?>('/Department')).thenThrow(
      DioException(requestOptions: RequestOptions(path: '/Department')),
    );
    await expectLater(api.departments(), throwsA(isA<DioException>()));

    when(() => dio.get<Object?>('/Department')).thenAnswer(
      (_) async => _ok([
        {'id': 1},
      ]),
    );

    expect(await api.departments(), hasLength(1));
  });

  test(
    'cities y attractions usan la ruta del departamento y cachean por id',
    () async {
      when(() => dio.get<Object?>('/Department/5/cities')).thenAnswer(
        (_) async => _ok([
          {'id': 10},
        ]),
      );
      when(() => dio.get<Object?>('/Department/5/touristicattractions'))
          .thenAnswer(
            (_) async => _ok([
              {'id': 20},
              {'id': 21},
            ]),
          );
      when(() => dio.get<Object?>('/Department/6/cities'))
          .thenAnswer((_) async => _ok([]));

      await api.cities(5);
      await api.cities(5);
      await api.cities(6);

      expect(await api.attractions(5), hasLength(2));
      verify(() => dio.get<Object?>('/Department/5/cities')).called(1);
      verify(() => dio.get<Object?>('/Department/6/cities')).called(1);
    },
  );
}
