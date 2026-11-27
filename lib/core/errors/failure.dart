/// Falla tipada de la capa de dominio/datos.
///
/// Todas las fallas llevan un [message] legible y opcionalmente un [statusCode]
/// HTTP asociado. Las UI nunca interpretan códigos de error directamente;
/// consumen [message] para mostrarlo al usuario.
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  String toString() =>
      '$runtimeType: $message${statusCode != null ? ' (status: $statusCode)' : ''}';
}

/// Falla del servidor (respuesta HTTP 5xx o error de lógica de negocio).
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

/// Falla de red / conectividad (sin respuesta del servidor).
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.statusCode});
}

/// Falla de autenticación / autorización (401, 403, token inválido).
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({required super.message, super.statusCode});
}

/// Recurso no encontrado (404).
class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message, super.statusCode});
}

/// Falla de validación de datos de entrada.
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.statusCode});
}

/// Falla de caché o almacenamiento local.
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.statusCode});
}
