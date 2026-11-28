import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

/// Lets an authenticated user choose an entry point they are allowed to use.
/// Only administrators can switch between all three role dashboards; other
/// accounts are limited to the role assigned to their profile.
class RoleSelectionPage extends ConsumerWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final role = UserRole.normalize(auth.rol);
    final isAdmin = UserRole.isAdmin(role);
    final choices = <({String role, String route, IconData icon, String detail})>[
      (
        role: UserRole.investor,
        route: '/inversionista',
        icon: Icons.trending_up,
        detail: 'Consulta empresas, inversiones y tu portafolio.',
      ),
      (
        role: UserRole.analyst,
        route: '/analista',
        icon: Icons.analytics_outlined,
        detail: 'Gestiona análisis e informes financieros.',
      ),
      (
        role: UserRole.admin,
        route: '/admin',
        icon: Icons.admin_panel_settings_outlined,
        detail: 'Administra usuarios y la configuración de la plataforma.',
      ),
    ].where((choice) => isAdmin || choice.role == role).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Elegir rol'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Text(
                '¿Con qué rol deseas ingresar?',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                auth.user?.nombre1.isNotEmpty == true
                    ? 'Hola, ${auth.user!.nombre1}. Selecciona un espacio de trabajo.'
                    : 'Selecciona un espacio de trabajo.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (choices.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Tu cuenta no tiene un rol asignado. Contacta al administrador.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              for (final choice in choices)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(child: Icon(choice.icon)),
                    title: Text(choice.role),
                    subtitle: Text(choice.detail),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(choice.route),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
