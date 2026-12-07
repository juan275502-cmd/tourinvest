import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/navigation/role_navigation.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/shared/widgets/section_widgets.dart';

/// Vista de solo lectura con los roles, sin exponer cédula ni fecha de nacimiento.
class VerificarRolesPage extends ConsumerStatefulWidget {
  const VerificarRolesPage({super.key});

  @override
  ConsumerState<VerificarRolesPage> createState() => _VerificarRolesPageState();
}

class _VerificarRolesPageState extends ConsumerState<VerificarRolesPage> {
  late Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _rolesFuture;

  @override
  void initState() {
    super.initState();
    _rolesFuture = _loadRoles();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _loadRoles() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('roles')
        .orderBy('nombre1')
        .get();
    return snapshot.docs;
  }

  Future<void> _refresh() async {
    final request = _loadRoles();
    setState(() => _rolesFuture = request);
    await request;
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final side = ((MediaQuery.sizeOf(context).width - 1100) / 2).clamp(
      20.0,
      double.infinity,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificación de roles'),
        actions: [
          IconButton(
            tooltip: 'Volver al panel',
            onPressed: () =>
                context.go(RoleNavigation.homeRouteForRole(auth.rol)),
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
        future: _rolesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  margin: const EdgeInsets.all(20),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 40,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No se pudieron consultar los roles',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          if (users.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 52,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No hay roles registrados',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Consulta de solo lectura. La autorización se valida con Firebase Authentication.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppTableCard(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Nombre')),
                      DataColumn(label: Text('Correo')),
                      DataColumn(label: Text('Rol asignado')),
                      DataColumn(label: Text('Estado')),
                    ],
                    rows: users.map((document) {
                      final data = document.data();
                      final estado = data['estado'] as String? ?? '';
                      return DataRow(
                        cells: [
                          DataCell(Text(data['nombre1'] as String? ?? '')),
                          DataCell(Text(data['correo'] as String? ?? '')),
                          DataCell(Text(data['rol'] as String? ?? 'Sin rol')),
                          DataCell(
                            StatusBadge(
                             label: estado,
                              positive: estado.toLowerCase() == 'activo',
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
