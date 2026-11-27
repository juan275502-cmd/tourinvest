import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/navigation/role_navigation.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

/// Pantalla de dashboard por rol. Redirige automáticamente a la pantalla
/// correspondiente según el rol del usuario autenticado.
class DashboardPlaceholderPage extends ConsumerWidget {
  const DashboardPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final rol = authState.rol;

    // Redirige al dashboard correspondiente según el rol.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authState.isAuthenticated) {
        context.go(RoleNavigation.homeRouteForRole(rol));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cargando...'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              final notifier = ref.read(authNotifierProvider.notifier);
              notifier.logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: const SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Redirigiendo a tu panel...'),
            ],
          ),
        ),
      ),
    );
  }
}
