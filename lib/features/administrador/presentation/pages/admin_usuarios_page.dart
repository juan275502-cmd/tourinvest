import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/features/colombia/presentation/widgets/colombia_explorer.dart';
import 'package:tourinvest/core/network/pdf_service.dart';
import 'package:tourinvest/features/administrador/presentation/state/admin_notifier.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';
import 'package:tourinvest/shared/widgets/configuracion_section.dart';

extension BuildContextExtensions on BuildContext {
  void mostrarMensajeGlobal(String mensaje) {
    // Guard against use across async gaps
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(mensaje)));
  }
}

class AdminUsuariosPage extends ConsumerStatefulWidget {
  const AdminUsuariosPage({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  ConsumerState<AdminUsuariosPage> createState() => _AdminUsuariosPageState();
}

class _AdminUsuariosPageState extends ConsumerState<AdminUsuariosPage> {
  late int _seccion;
  String _userQuery = '';
  final List<String> _titulos = const [
    'Usuarios',
    'Empresas',
    'Roles',
    'Auditorías',
    'Configuración',
    'Colombia',
  ];

  @override
  void initState() {
    super.initState();
    _seccion = widget.initialSection.clamp(0, _titulos.length - 1).toInt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(adminNotifierProvider.notifier).cargarUsuarios();
      ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminStateProvider);
    final empresasState = ref.watch(empresaStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/imgs/tourinvest.png', width: 30, height: 30),
            const SizedBox(width: 10),
            const Text('TourInvest'),
          ],
        ),
        actions: [
          if (ref.watch(authStateProvider).user case final user?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  '${user.nombre1} · ${user.rol}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () =>
                ref.read(adminNotifierProvider.notifier).cargarUsuarios(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: Text(
                'TourInvest',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            for (int i = 0; i < _titulos.length; i++)
              ListTile(
                leading: Icon(_iconoSeccion(i)),
                title: Text(_titulos[i]),
                selected: _seccion == i,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _seccion = i);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesion'),
              onTap: () {
                Navigator.pop(context);
                ref.read(authNotifierProvider.notifier).logout();
              },
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            if (constraints.maxWidth >= 1000)
              DashboardSidebar(
                titles: _titulos,
                icons: List.generate(_titulos.length, _iconoSeccion),
                selectedIndex: _seccion,
                onSelected: (index) => setState(() => _seccion = index),
                onLogout: () =>
                    ref.read(authNotifierProvider.notifier).logout(),
              ),
            Expanded(
              child: SafeArea(
                child: IndexedStack(
                  index: _seccion,
                  children: [
                    _vistaUsuarios(context, ref, state),
                    _vistaEmpresas(context, ref, empresasState),
                    _vistaRoles(context),
                    _seccion == 3
                        ? _vistaAuditorias(context)
                        : const SizedBox.shrink(),
                    _seccion == 4
                        ? _vistaConfiguracion(context, ref, state)
                        : const SizedBox.shrink(),
                    _vistaColombia(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconoSeccion(int i) {
    switch (i) {
      case 0:
        return Icons.people;
      case 1:
        return Icons.business;
      case 2:
        return Icons.security;
      case 3:
        return Icons.history;
      case 4:
        return Icons.settings;
      default:
        return Icons.map;
    }
  }

  Widget _vistaUsuarios(BuildContext context, WidgetRef ref, AdminState state) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(adminNotifierProvider.notifier).cargarUsuarios();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Panel de Administrador',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Gestión, acceso y trazabilidad',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gestión de Usuarios',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 140,
                  child: ElevatedButton(
                    onPressed: () => _mostrarCrearUsuario(ref),
                    child: const Text('+ Crear usuario'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              onChanged: (value) =>
                  setState(() => _userQuery = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o correo...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            if (state.isLoading && state.usuarios.isEmpty) const AppLoading(),
            if (state.error != null && state.usuarios.isEmpty)
              AppErrorMessage(
                message: state.error!.message,
                onRetry: () =>
                    ref.read(adminNotifierProvider.notifier).cargarUsuarios(),
              ),
            if (state.usuarios.isEmpty && !state.isLoading)
              const Text('Sin usuarios disponibles.')
            else if (state.usuarios.isNotEmpty &&
                _filteredUsers(state.usuarios).isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No hay usuarios que coincidan con la búsqueda.'),
              )
            else if (state.usuarios.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Nombre')),
                    DataColumn(label: Text('Correo')),
                    DataColumn(label: Text('Rol')),
                    DataColumn(label: Text('Estado')),
                    DataColumn(label: Text('Acciones')),
                  ],
                  rows: _filteredUsers(state.usuarios)
                      .map(
                        (u) => DataRow(
                          cells: [
                            DataCell(Text(u.nombre)),
                            DataCell(Text(u.correo)),
                            DataCell(Text(u.rol)),
                            DataCell(Text(u.estado)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Editar nombre',
                                    onPressed: () => _editarUsuario(ref, u),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  TextButton(
                                    onPressed: () => u.activo
                                        ? ref
                                              .read(
                                                adminNotifierProvider.notifier,
                                              )
                                              .suspenderUsuario(u.id)
                                        : ref
                                              .read(
                                                adminNotifierProvider.notifier,
                                              )
                                              .activarUsuario(u.id),
                                    child: Text(
                                      u.activo ? 'Suspender' : 'Activar',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Un usuario con datos asociados (portafolios, alertas o reportes) no se puede eliminar: suspensionelo.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (state.actionMessage != null) ...[
              const SizedBox(height: 8),
              Text(state.actionMessage!),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editarUsuario(WidgetRef ref, AppUser user) async {
    final name = TextEditingController(text: user.nombre);
    final surname = TextEditingController(text: user.apellido);
    final formKey = GlobalKey<FormState>();
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Editar usuario'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: _required,
                ),
                TextFormField(
                  controller: surname,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: _required,
                ),
                const SizedBox(height: 8),
                Text('Correo: ${user.correo}'),
                Text(
                  'Rol: ${user.rol}. Los cambios de rol deben hacerse desde una sesión administrativa autorizada.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await ref
                    .read(adminNotifierProvider.notifier)
                    .actualizarUsuario(
                      user.id,
                      AppUser(
                        id: user.id,
                        nombre: name.text.trim(),
                        apellido: surname.text.trim(),
                        correo: user.correo,
                        cedula: user.cedula,
                        fechaNacimiento: user.fechaNacimiento,
                        rol: user.rol,
                        estado: user.estado,
                      ),
                    );
                if (dialogContext.mounted &&
                    ref.read(adminStateProvider).error == null) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      );
      if (saved == true && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Usuario actualizado.')));
      }
      final error = ref.read(adminStateProvider).error;
      if (error != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      name.dispose();
      surname.dispose();
    }
  }

  List<AppUser> _filteredUsers(List<AppUser> users) => users
      .where(
        (user) =>
            user.nombre.toLowerCase().contains(_userQuery) ||
            user.correo.toLowerCase().contains(_userQuery),
      )
      .toList();

  Future<void> _mostrarCrearUsuario(WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final surnameController = TextEditingController();
    final idController = TextEditingController();
    final birthController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    var role = 'Analista';
    try {
      final created = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Crear cuenta'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Ingresa el nombre'
                          : null,
                    ),
                    TextFormField(
                      controller: surnameController,
                      maxLength: 100,
                      decoration: const InputDecoration(labelText: 'Apellido'),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: idController,
                      maxLength: 20,
                      decoration: const InputDecoration(labelText: 'Cédula'),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: birthController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Fecha de nacimiento',
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          birthController.text =
                              '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                        }
                      },
                      validator: _required,
                    ),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Correo'),
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Ingresa un correo válido'
                          : null,
                    ),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña temporal',
                      ),
                      validator: (v) => (v?.length ?? 0) < 8
                          ? 'Usa al menos 8 caracteres'
                          : null,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Rol'),
                      items: const [
                        DropdownMenuItem(
                          value: 'Analista',
                          child: Text('Analista'),
                        ),
                        DropdownMenuItem(
                          value: 'Inversionista',
                          child: Text('Inversionista'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => role = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  await ref
                      .read(adminNotifierProvider.notifier)
                      .crearUsuario(
                        AppUser(
                          id: '',
                          nombre: nameController.text.trim(),
                          correo: emailController.text.trim(),
                          rol: role,
                          estado: 'Activo',
                          apellido: surnameController.text.trim(),
                          cedula: idController.text.trim(),
                          fechaNacimiento: birthController.text.trim(),
                        ),
                        passwordController.text,
                      );
                  if (!dialogContext.mounted) return;
                  if (ref.read(adminStateProvider).error == null) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Crear'),
              ),
            ],
          ),
        ),
      );
      if (!messenger.mounted) return;
      if (created == true) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Cuenta creada. Comparte la contraseña temporal de forma segura.',
            ),
          ),
        );
      }
      final error = ref.read(adminStateProvider).error;
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      nameController.dispose();
      surnameController.dispose();
      idController.dispose();
      birthController.dispose();
      emailController.dispose();
      passwordController.dispose();
    }
  }

  Widget _vistaEmpresas(
    BuildContext context,
    WidgetRef ref,
    EmpresaState state,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestión de Empresas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _mostrarCrearEmpresa(ref),
                icon: const Icon(Icons.add_business),
                label: const Text('Nueva empresa'),
              ),
            ),
            if (state.isLoading) const AppLoading(),
            if (state.error != null)
              AppErrorMessage(
                message: state.error!.message,
                onRetry: () =>
                    ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
              ),
            if (state.empresas.isEmpty && !state.isLoading)
              const Text('Sin empresas disponibles.')
            else if (state.empresas.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Empresa')),
                    DataColumn(label: Text('Símbolo')),
                    DataColumn(label: Text('Sector')),
                    DataColumn(label: Text('Precio')),
                    DataColumn(label: Text('Variación')),
                    DataColumn(label: Text('Acciones')),
                  ],
                  rows: state.empresas
                      .map(
                        (company) => DataRow(
                          cells: [
                            DataCell(Text(company.nombre)),
                            DataCell(Text(company.simbolo)),
                            DataCell(Text(company.sector)),
                            DataCell(
                              Text('\$${company.precio.toStringAsFixed(2)}'),
                            ),
                            DataCell(
                              Text(
                                '${company.variacionPorcentual.toStringAsFixed(2)}%',
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Editar empresa',
                                    onPressed: () =>
                                        _mostrarCrearEmpresa(ref, company),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar empresa',
                                    onPressed: () =>
                                        _confirmarEliminarEmpresa(ref, company),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _mostrarCrearEmpresa(WidgetRef ref, [Empresa? existing]) async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.nombre ?? '');
    final symbol = TextEditingController(text: existing?.simbolo ?? '');
    final sector = TextEditingController(text: existing?.sector ?? '');
    final price = TextEditingController(
      text: existing?.precio.toString() ?? '',
    );
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            existing == null ? 'Agregar empresa al catálogo' : 'Editar empresa',
          ),
          content: Form(
            key: form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: symbol,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Símbolo'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: sector,
                    decoration: const InputDecoration(labelText: 'Sector'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Precio de referencia',
                    ),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      return n == null || n <= 0
                          ? 'Ingresa un precio mayor que cero'
                          : null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (!form.currentState!.validate()) return;
                final company = Empresa(
                  id: existing?.id ?? '',
                  nombre: name.text.trim(),
                  simbolo: symbol.text.trim().toUpperCase(),
                  sector: sector.text.trim(),
                  pais: existing?.pais ?? 'Colombia',
                  precio: double.parse(price.text.trim().replaceAll(',', '.')),
                  variacionPorcentual: existing?.variacionPorcentual ?? 0,
                );
                final notifier = ref.read(empresaNotifierProvider.notifier);
                if (existing == null) {
                  await notifier.crearEmpresa(company);
                } else {
                  await notifier.actualizarEmpresa(company);
                }
                if (dialogContext.mounted &&
                    ref.read(empresaStateProvider).error == null) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      );
      if (saved == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existing == null
                  ? 'Empresa agregada al catálogo.'
                  : 'Empresa actualizada.',
            ),
          ),
        );
      }
      final error = ref.read(empresaStateProvider).error;
      if (error != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      name.dispose();
      symbol.dispose();
      sector.dispose();
      price.dispose();
    }
  }

  Future<void> _confirmarEliminarEmpresa(WidgetRef ref, Empresa company) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar empresa'),
        content: Text(
          '¿Eliminar ${company.nombre} (${company.simbolo})? La operación se bloqueará si tiene inversiones o alertas asociadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref
        .read(empresaNotifierProvider.notifier)
        .eliminarEmpresa(company.id, company.simbolo);
    if (!mounted) return;
    final error = ref.read(empresaStateProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error?.message ?? 'Empresa eliminada.')),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obligatorio' : null;

  Widget _vistaRoles(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Roles del sistema',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Rol')),
                DataColumn(label: Text('Permisos')),
              ],
              rows: const [
                DataRow(
                  cells: [
                    DataCell(Text('Administrador')),
                    DataCell(Text('Gestionar usuarios, roles y auditorías')),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text('Analista')),
                    DataCell(
                      Text(
                        'Gestionar empresas, crear análisis, generar reportes',
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(Text('Inversionista')),
                    DataCell(Text('Consultar portafolio, alertas y noticias')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vistaAuditorias(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('auditorias')
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No se pudieron cargar auditorías: ${snapshot.error}',
              ),
            ),
          );
        }
        if (!snapshot.hasData) return const AppLoading();
        final events = snapshot.data!.docs;
        if (events.isEmpty) {
          return const Center(child: Text('Aún no hay acciones registradas.'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Auditorías recientes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...events.map((event) {
              final data = event.data();
              final timestamp = data['createdAt'];
              final date = timestamp is Timestamp
                  ? timestamp.toDate().toLocal().toString().substring(0, 16)
                  : 'Pendiente';
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(
                    data['description']?.toString() ??
                        data['action']?.toString() ??
                        'Acción',
                  ),
                  subtitle: Text(
                    '${data['actorEmail'] ?? 'Administrador'} · $date',
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _vistaConfiguracion(
    BuildContext context,
    WidgetRef ref,
    AdminState state,
  ) {
    return ConfiguracionSection(
      nombreUsuario: ref.watch(authStateProvider).user?.nombre1 ?? '-',
      onDescargarPdf: () => _descargarPdfReporte(ref),
    );
  }

  Widget _vistaColombia(BuildContext context) {
    return const ColombiaExplorer();
  }

  Future<void> _descargarPdfReporte(WidgetRef ref) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final state = ref.read(adminStateProvider);
      final pdfBytes = await PdfService.generarPdf(
        titulo: 'Reporte Administrador',
        lineas: [
          'Usuarios registrados: ${state.usuarios.length}',
          'Usuarios activos: ${state.usuarios.where((u) => u.activo).length}',
          'Usuarios suspendidos: ${state.usuarios.where((u) => !u.activo).length}',
          'Listado:',
          ...state.usuarios.map(
            (u) => '${u.nombre} · ${u.correo} · ${u.rol} · ${u.estado}',
          ),
        ],
      );
      if (mounted) {
        await PdfService.imprimirPdf(pdfBytes, titulo: 'Reporte Administrador');
        if (!messenger.mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('PDF descargado e impreso correctamente'),
          ),
        );
      }
    } catch (e) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error al crear el PDF: $e')),
        );
      }
    }
  }
}
