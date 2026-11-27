import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/navigation/role_navigation.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';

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
              child: Text(
                'No se pudieron consultar los roles: ${snapshot.error}',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          if (users.isEmpty) {
            return const Center(child: Text('No hay roles registrados.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Consulta de solo lectura. La autorización se valida con Firebase Authentication.',
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Nombre')),
                      DataColumn(label: Text('Correo')),
                      DataColumn(label: Text('Rol asignado')),
                      DataColumn(label: Text('Estado')),
                    ],
                    rows: users.map((document) {
                      final data = document.data();
                      return DataRow(
                        cells: [
                          DataCell(Text(data['nombre1'] as String? ?? '')),
                          DataCell(Text(data['correo'] as String? ?? '')),
                          DataCell(Text(data['rol'] as String? ?? 'Sin rol')),
                          DataCell(Text(data['estado'] as String? ?? '')),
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
