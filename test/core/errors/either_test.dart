//test/core/errors/either_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/core/errors/either.dart';
import 'package:tourinvest/core/errors/failure.dart';

void main() {
  group('Either', () {
    final right = Either<Failure, int>.right(42);
    final left = Either<Failure, int>.left(ServerFailure(message: 'fallo'));

    test('isRight / isLeft reflejan el lado correcto', () {
      expect(right.isRight, isTrue);
      expect(right.isLeft, isFalse);
      expect(left.isLeft, isTrue);
      expect(left.isRight, isFalse);
    });

    test('fold ejecuta la rama correcta', () {
      expect(right.fold((f) => -1, (v) => v), 42);
      expect(left.fold((f) => f.message, (v) => 'ok'), 'fallo');
    });

    test('map transforma solo el lado derecho', () {
      final mapped = right.map((v) => v * 2);
      expect(mapped.isRight, isTrue);
      expect(mapped.fold((_) => -1, (v) => v), 84);

      final mappedLeft = left.map((v) => v * 2);
      expect(mappedLeft.isLeft, isTrue);
    });

    test('flatMap encadena operaciones propagando fallas', () {
      final chained = right.flatMap(
        (v) => Either<Failure, String>.right('v$v'),
      );
      expect(chained.isRight, isTrue);

      final chainedLeft = left.flatMap(
        (v) => Either<Failure, String>.right('v$v'),
      );
      expect(chainedLeft.isLeft, isTrue);
    });
  });
}
