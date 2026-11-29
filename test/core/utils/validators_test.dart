//test/core/utils/validators_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/core/utils/validators.dart';

void main() {
  group('Validators.required', () {
    test('rechaza vacío y solo espacios', () {
      expect(
        Validators.required(null, field: 'Nombres'),
        'Nombres es obligatorio',
      );
      expect(
        Validators.required('   ', field: 'Nombres'),
        'Nombres es obligatorio',
      );
    });

    test('acepta valor con contenido', () {
      expect(Validators.required('Ana María', field: 'Nombres'), isNull);
    });
  });

  group('Validators.email', () {
    test('acepta formato válido', () {
      expect(Validators.email('vale.lor@tourinvest.com'), isNull);
    });

    test('rechaza dominio sin TLD y formato inválido', () {
      expect(Validators.email('vale.lor@tourinvest'), isNotNull);
      expect(Validators.email('no-correo'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });
  });

  group('Validators.password (política del sistema)', () {
    test('acepta contraseña que cumple la política', () {
      expect(Validators.password('TourInvest2026*!'), isNull);
    });

    test('rechaza longitud fuera del rango 12-72', () {
      expect(Validators.password('123456'), isNotNull);
      expect(Validators.password('Aa1!' * 30), isNotNull); // 120 > 72
    });

    test('exige mínimo 2 de cada clase de carácter', () {
      expect(
        Validators.password('aaaaaaaaaaaa'),
        isNotNull,
      ); // sin mayúsc/núm/especiales
      expect(Validators.password('AAAAAAAAAAAA'), isNotNull);
      expect(Validators.password('aaaaaaaaaaaa1'), isNotNull);
      expect(
        Validators.password('Aabbbbbbbbbb!'),
        isNotNull,
      ); // 1 mayúscula, 1 especial
    });

    test('las tildes cuentan como letra', () {
      // 2 mayú (Á,É), 2 min (á,í), 2 números, 2 especiales
      expect(Validators.password('ÁÉáí1234!@##'), isNull);
    });
  });

  group('Validators.birthDate (fecha de nacimiento)', () {
    test('acepta fecha válida de mayor de edad', () {
      expect(Validators.birthDate('1990-05-10'), isNull);
    });

    test('rechaza formato inválido', () {
      expect(Validators.birthDate('no-fecha'), 'Usa el formato AAAA-MM-DD');
      expect(Validators.birthDate('2023-02-30'), isNotNull);
    });

    test('rechaza fechas futuras', () {
      expect(
        Validators.birthDate('2999-01-01'),
        'La fecha debe ser anterior a hoy',
      );
    });

    test('rechaza menores de 18 años', () {
      final hoy = DateTime.now();
      final hace17 = DateTime(hoy.year - 17, hoy.month, hoy.day);
      expect(Validators.birthDate(_fmt(hace17)), 'Debes ser mayor de 18 años');
    });

    test('acepta quien cumple 18 hoy', () {
      final hoy = DateTime.now();
      final hace18 = DateTime(hoy.year - 18, hoy.month, hoy.day);
      expect(Validators.birthDate(_fmt(hace18)), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('exige coincidencia', () {
      expect(
        Validators.confirmPassword('una-contraseña', 'otra'),
        'Las contraseñas no coinciden',
      );
      expect(
        Validators.confirmPassword('TourInvest2026*!', 'TourInvest2026*!'),
        isNull,
      );
    });
  });
}

String _fmt(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
