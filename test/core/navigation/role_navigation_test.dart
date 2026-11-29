//test/core/navigation/role_navigation_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/core/navigation/role_navigation.dart';

void main() {
  group('RoleNavigation.publicPaths', () {
    test('incluye las rutas de autenticación', () {
      expect(RoleNavigation.publicPaths, contains('/login'));
      expect(RoleNavigation.publicPaths, contains('/registro'));
      expect(RoleNavigation.publicPaths, contains('/recuperar'));
    });

    test('no incluye las rutas privadas', () {
      expect(RoleNavigation.publicPaths, isNot(contains('/dashboard')));
      expect(RoleNavigation.publicPaths, isNot(contains('/admin')));
    });
  });

  group('RoleNavigation.requiredRoleFor', () {
    test('devuelve null para rutas públicas', () {
      expect(RoleNavigation.requiredRoleFor('/login'), isNull);
      expect(RoleNavigation.requiredRoleFor('/registro'), isNull);
      expect(RoleNavigation.requiredRoleFor('/recuperar'), isNull);
    });

    test('devuelve null para el dashboard (cualquier rol autenticado)', () {
      expect(RoleNavigation.requiredRoleFor('/dashboard'), isNull);
    });

    test('mapea cada prefijo protegido a su rol', () {
      expect(
        RoleNavigation.requiredRoleFor('/inversionista'),
        UserRole.investor,
      );
      expect(RoleNavigation.requiredRoleFor('/empresas'), UserRole.investor);
      expect(RoleNavigation.requiredRoleFor('/analista'), UserRole.analyst);
      expect(RoleNavigation.requiredRoleFor('/admin'), UserRole.admin);
    });

    test('resuelve rutas con parametros por prefijo', () {
      expect(RoleNavigation.requiredRoleFor('/empresas/e1'), UserRole.investor);
    });

    test('no confunde prefijos similares', () {
      expect(RoleNavigation.requiredRoleFor('/administracion'), isNull);
    });
  });

  group('RoleNavigation.homeRouteForRole', () {
    test('devuelve la pantalla de inicio de cada rol', () {
      expect(RoleNavigation.homeRouteForRole(UserRole.admin), '/admin');
      expect(RoleNavigation.homeRouteForRole(UserRole.analyst), '/analista');
      expect(
        RoleNavigation.homeRouteForRole(UserRole.investor),
        '/inversionista',
      );
    });

    test('cae al dashboard con rol desconocido o null', () {
      expect(RoleNavigation.homeRouteForRole(null), '/dashboard');
      expect(RoleNavigation.homeRouteForRole('OTRO'), '/dashboard');
    });
  });
}
