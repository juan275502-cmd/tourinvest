//test/core/errors/failure_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/core/errors/failure.dart';

void main() {
  test('toString sin statusCode', () {
    expect(
      const ServerFailure(message: 'boom').toString(),
      'ServerFailure: boom',
    );
  });

  test('toString con statusCode', () {
    expect(
      const UnauthorizedFailure(message: 'no', statusCode: 401).toString(),
      'UnauthorizedFailure: no (status: 401)',
    );
  });

  test('todos los subtipos son Failure y conservan message/statusCode', () {
    const fallas = <Failure>[
      ServerFailure(message: 'a', statusCode: 500),
      NetworkFailure(message: 'a', statusCode: 500),
      UnauthorizedFailure(message: 'a', statusCode: 500),
      NotFoundFailure(message: 'a', statusCode: 500),
      ValidationFailure(message: 'a', statusCode: 500),
      CacheFailure(message: 'a', statusCode: 500),
    ];
    for (final f in fallas) {
      expect(f.message, 'a');
      expect(f.statusCode, 500);
    }
  });
}
