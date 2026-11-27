/// DTO de solicitud de registro de usuario.
class RegisterRequest {
  const RegisterRequest({
    required this.nombre1,
    required this.apellido1,
    required this.cedula,
    required this.correo,
    required this.fechaNacimiento,
    required this.password,
    required this.confirmarContrasena,
  });

  final String nombre1;
  final String apellido1;
  final String cedula;
  final String correo;
  final String fechaNacimiento;
  final String password;
  final String confirmarContrasena;

  Map<String, dynamic> toJson() => {
    'nombre1': nombre1,
    'apellido1': apellido1,
    'cedula': cedula,
    'correo': correo,
    'fechaNacimiento': fechaNacimiento,
    'contrasena': password,
    'confirmarContrasena': confirmarContrasena,
  };
}
