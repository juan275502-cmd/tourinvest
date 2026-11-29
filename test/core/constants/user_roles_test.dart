//test/core/constants/user_roles_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart';

void main() {
  group('UserRole.normalize', () {
    test('tolera mayúsculas y espacios', () {
      expect(UserRole.normalize(' ADMINISTRADOR '), UserRole.admin);
      expect(UserRole.normalize('analista'), UserRole.analyst);
      expect(UserRole.normalize('Inversionista'), UserRole.investor);
      expect(UserRole.normalize('superusuario'), UserRole.superUser);
    });

    test('null/vacío → null; desconocido se devuelve limpio', () {
      expect(UserRole.normalize(null), isNull);
      expect(UserRole.normalize('   '), isNull);
      expect(UserRole.normalize(' Otro '), 'Otro');
    });
  });

  group('User', () {
    const base = User(
      id: '1',
      nombre1: 'Ana',
      correo: 'a@b.com',
      rol: 'ADMINISTRADOR',
    );

    test('flags de rol usan comparación normalizada', () {
      expect(base.isAdmin, isTrue);
      expect(base.isAnalyst, isFalse);
      expect(base.isInvestor, isFalse);
    });

    test('isAuthenticated depende del token', () {
      expect(base.isAuthenticated, isFalse);
      expect(
        User.fromJson({...base.toJson(), 'token': 'abc'}).isAuthenticated,
        isTrue,
      );
    });

    test('toJson/fromJson ida y vuelta con defaults', () {
      final u = User.fromJson({
        'id': '1',
        'nombre1': 'Ana',
        'correo': 'a@b.com',
        'rol': 'Analista',
      });
      expect(u.isLocal, isFalse);
      expect(u.canVerifyRoles, isFalse);
      expect(User.fromJson(u.toJson()), u);
    });

    test('igualdad solo por id', () {
      const otro = User(
        id: '1',
        nombre1: 'X',
        correo: 'x@y.com',
        rol: 'Analista',
      );
      expect(base, otro);
      expect(base.hashCode, otro.hashCode);
    });
  });
}
