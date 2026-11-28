import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/core/navigation/role_navigation.dart';
import 'package:tourinvest/features/administrador/presentation/pages/admin_usuarios_page.dart';
import 'package:tourinvest/features/administrador/presentation/pages/verificar_roles_page.dart';
import 'package:tourinvest/features/analista/presentation/pages/analista_reportes_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/dashboard_placeholder.dart';
import 'package:tourinvest/features/authentication/presentation/pages/login_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/landing_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/recover_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/register_page.dart';
import 'package:tourinvest/features/authentication/presentation/pages/role_selection_page.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/features/empresas/presentation/pages/empresas_pages.dart';
import 'package:tourinvest/features/inversionista/presentation/pages/inversionista_home_page.dart';

/// Redirección de navegación según el estado de autenticación y el rol.
///
/// Reglas de negocio (igual que antes, reexportadas para no perder el
/// comportamiento actual):
/// - Sin sesión: cualquier ruta protegida (incluido `/dashboard`) lleva a `/login`.
/// - Con sesión: las rutas públicas de autenticación llevan al selector de rol.
/// - Con sesión: si la ruta solicitada pertenece a otro rol, se redirige al
///   inicio del rol del usuario.
String? redirectForRole(Ref ref, GoRouterState state) {
  final auth = ref.read(authNotifierProvider);
  final location = state.uri.path;
  final isPublic = RoleNavigation.publicPaths.contains(location);
  final requiredRole = RoleNavigation.requiredRoleFor(location);

  if (!auth.isAuthenticated) {
    return isPublic ? null : '/login';
  }

  if (isPublic) {
    return '/seleccionar-rol';
  }

  if (location == '/seleccionar-rol') {
    return null;
  }

  if (location == '/verificar-roles') {
    return UserRole.isAdmin(auth.rol) || auth.canVerifyRoles
        ? null
        : RoleNavigation.homeRouteForRole(auth.rol);
  }

  if (requiredRole != null && requiredRole != auth.rol) {
    // El administrador puede acceder a todos los paneles.
    if (!UserRole.isAdmin(auth.rol)) {
      return RoleNavigation.homeRouteForRole(auth.rol);
    }
  }

  return null;
}

/// Configuración centralizada de navegación con [go_router].
///
/// Todo el árbol de rutas, los parámetros y las redirecciones viven aquí.
/// Las pantallas se consumen desde `features/<feature>/presentation`.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, _) => refreshNotifier.value++);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) => redirectForRole(ref, state),
    routes: [
      GoRoute(
        path: '/',
        name: 'inicio',
        builder: (context, state) => const LandingPage(),
      ),
      // ---- Autenticación (públicas) ----
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/registro',
        name: 'registro',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/recuperar',
        name: 'recuperar',
        builder: (context, state) => const RecoverPage(),
      ),
      GoRoute(
        path: '/seleccionar-rol',
        name: 'seleccionarRol',
        builder: (context, state) => const RoleSelectionPage(),
      ),

      // ---- Dashboard / home global ----
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPlaceholderPage(),
      ),

      // ---- Inversionista ----
      GoRoute(
        path: '/inversionista',
        name: 'inversionista',
        builder: (context, state) => InversionistaHomePage(
          initialSection:
              int.tryParse(state.uri.queryParameters['section'] ?? '') ?? 0,
        ),
      ),

      // ---- Empresas ----
      GoRoute(
        path: '/empresas',
        name: 'empresas',
        builder: (context, state) => const EmpresasListPage(),
      ),
      GoRoute(
        path: '/empresas/:id',
        name: 'empresaDetalle',
        builder: (context, state) =>
            EmpresaDetallePage(id: state.pathParameters['id']!),
      ),

      // ---- Analista ----
      GoRoute(
        path: '/analista',
        name: 'analista',
        builder: (context, state) => AnalistaReportesPage(
          initialSection:
              int.tryParse(state.uri.queryParameters['section'] ?? '') ?? 0,
        ),
      ),

      // ---- Administrador ----
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => AdminUsuariosPage(
          initialSection:
              int.tryParse(state.uri.queryParameters['section'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/verificar-roles',
        name: 'verificarRoles',
        builder: (context, state) => const VerificarRolesPage(),
      ),
    ],
    // Ruta no reconocida: no dejar al usuario colgar en pantalla blanca.
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('404 — Página no encontrada')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('La ruta ${state.uri.path} no existe.'),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Volver al inicio'),
            ),
          ],
        ),
      ),
    ),
  );

  ref.onDispose(router.dispose);
  return router;
});
