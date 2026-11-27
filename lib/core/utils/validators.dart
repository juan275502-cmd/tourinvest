import 'package:characters/characters.dart';

/// Validadores de formulario reutilizables.
///
/// Las reglas coinciden con la política de validación documentada en
/// `PRUEBAS_VALIDACION.md` (contraseña y fecha de nacimiento).
class Validators {
  Validators._();

  static const int passwordMinLength = 12;
  static const int passwordMaxLength = 72;

  /// Valida que el campo no esté vacío (ignorando solo espacios).
  static String? required(String? value, {String field = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio';
    }
    return null;
  }

  /// Valida formato de correo electrónico.
  static String? email(String? value) {
    final requiredError = required(value, field: 'Correo');
    if (requiredError != null) return requiredError;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  /// Valida contraseña según la política del sistema.
  ///
  /// Reglas (ver `PRUEBAS_VALIDACION.md`): 12–72 caracteres, mínimo 2
  /// mayúsculas, 2 minúsculas, 2 números y 2 caracteres especiales.
  /// Las letras acentuadas cuentan como letra (no como especial).
  static String? password(String? value) {
    final requiredError = required(value, field: 'Contraseña');
    if (requiredError != null) return requiredError;
    final pass = value!.trim();
    if (pass.length < passwordMinLength || pass.length > passwordMaxLength) {
      return 'Entre $passwordMinLength y $passwordMaxLength caracteres';
    }
    final upper = RegExp(r'\p{Lu}', unicode: true);
    final lower = RegExp(r'\p{Ll}', unicode: true);
    final digit = RegExp(r'[0-9]');
    final letter = RegExp(r'\p{L}', unicode: true);
    final chars = pass.characters;
    final upperCount = chars.where((c) => upper.hasMatch(c)).length;
    final lowerCount = chars.where((c) => lower.hasMatch(c)).length;
    final digitCount = chars.where((c) => digit.hasMatch(c)).length;
    // Especial: no es letra ni dígito ASCII (acentos cuentan como letra).
    final specialCount = chars
        .where((c) => !letter.hasMatch(c) && !digit.hasMatch(c))
        .length;
    if (upperCount < 2 ||
        lowerCount < 2 ||
        digitCount < 2 ||
        specialCount < 2) {
      return 'Mínimo 2 mayúsculas, 2 minúsculas, 2 números y 2 especiales';
    }
    return null;
  }

  /// Valida fecha de nacimiento (AAAA-MM-DD, ≥18 años, anterior a hoy).
  static String? birthDate(String? value) {
    final requiredError = required(value, field: 'Fecha de nacimiento');
    if (requiredError != null) return requiredError;
    try {
      final parsed = DateTime.parse(value!.trim());
      final today = DateTime.now();
      if (parsed.isAfter(today)) {
        return 'La fecha debe ser anterior a hoy';
      }
      final edad =
          today.year -
          parsed.year -
          (today.month < parsed.month ||
                  (today.month == parsed.month && today.day < parsed.day)
              ? 1
              : 0);
      if (edad < 18) {
        return 'Debes ser mayor de 18 años';
      }
      return null;
    } on FormatException {
      return 'Usa el formato AAAA-MM-DD';
    }
  }

  /// Valida que dos contraseñas coincidan.
  static String? confirmPassword(String? value, String? password) {
    final requiredError = required(value, field: 'Confirmar contraseña');
    if (requiredError != null) return requiredError;
    if (value != password) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }
}
