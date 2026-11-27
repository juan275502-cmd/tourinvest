import 'package:cloud_firestore/cloud_firestore.dart';

/// Entidad de dominio: un usuario del sistema (gestión de administrador).
/// Los valores de rol y estado coinciden con los del backend:
///   rol: 'Administrador' | 'Analista' | 'Inversionista'
///   estado: 'Activo' | 'Suspendido'
class AppUser {
  const AppUser({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.estado,
    this.apellido = '',
    this.cedula = '',
    this.fechaNacimiento = '',
  });

  final String id;
  final String nombre;
  final String correo;
  final String rol; // 'Administrador' | 'Analista' | 'Inversionista'
  final String estado; // 'Activo' | 'Suspendido'
  final String apellido;
  final String cedula;
  final String fechaNacimiento;

  bool get activo => estado.toLowerCase() == 'activo';

  /// Convierte un documento de Firestore a entidad AppUser.
  factory AppUser.fromFirestore(String id, Map<String, dynamic> data) {
    final fechaNacimiento = data['fechaNacimiento'];
    return AppUser(
      id: id.isNotEmpty ? id : data['id'] ?? '',
      nombre: data['nombre'] as String? ?? data['nombre1'] as String? ?? '',
      correo: data['correo'] as String? ?? '',
      rol: data['rol'] as String? ?? 'Inversionista',
      estado: data['estado'] as String? ?? 'Activo',
      apellido: data['apellido1'] as String? ?? '',
      cedula: data['cedula'] as String? ?? '',
      fechaNacimiento: fechaNacimiento is Timestamp
          ? fechaNacimiento.toDate().toIso8601String().split('T').first
          : fechaNacimiento is DateTime
          ? fechaNacimiento.toIso8601String().split('T').first
          : fechaNacimiento is String
          ? fechaNacimiento
          : '',
    );
  }

  /// Convierte la entidad AppUser a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'rol': rol,
    'estado': estado,
    'apellido1': apellido,
    'cedula': cedula,
    'fechaNacimiento': fechaNacimiento,
  };

  /// Convierte la entidad AppUser a un mapa (DTO para el repositorio).
  Map<String, dynamic> toDto() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'rol': rol,
    'estado': estado,
    'apellido1': apellido,
    'cedula': cedula,
    'fechaNacimiento': fechaNacimiento,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AppUser && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
