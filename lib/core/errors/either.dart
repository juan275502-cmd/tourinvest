import 'package:tourinvest/core/errors/failure.dart';

/// Resultado de una operación que puede fallar.
///
/// `Right` representa éxito, `Left` representa una falla tipada ([Failure]).
/// Permite encadenar operaciones sin try/catch dispersos en la UI.
/// El lado se guarda explícitamente para que `Either.right(null)` sea un
/// éxito válido en operaciones que retornan `void`.
class Either<L, R> {
  final L? _left;
  final R? _right;
  final bool isLeft;
  final bool isRight;

  const Either._(this._left, this._right, this.isLeft, this.isRight);

  /// Crea una [Either] con un valor de falla (izquierda).
  factory Either.left(L value) => Either._(value, null, true, false);

  /// Crea una [Either] con un valor de éxito (derecha).
  factory Either.right(R value) => Either._(null, value, false, true);

  /// Ejecuta [onLeft] si es falla o [onRight] si es éxito, devolviendo [T].
  T fold<T>(T Function(L) onLeft, T Function(R) onRight) {
    if (isLeft) return onLeft(_left as L);
    return onRight(_right as R);
  }

  /// Transforma el valor de éxito; si es falla, la propaga.
  Either<L, R2> map<R2>(R2 Function(R) f) {
    if (isLeft) return Either.left(_left as L);
    return Either.right(f(_right as R));
  }

  /// Enlaza (bind) una operación que devuelve [Either]; propaga fallas.
  Either<L, R2> flatMap<R2>(Either<L, R2> Function(R) f) {
    if (isLeft) return Either.left(_left as L);
    return f(_right as R);
  }
}
