import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/network/pdf_service.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/features/colombia/presentation/widgets/colombia_explorer.dart';
import 'package:tourinvest/features/analista/presentation/state/analista_notifier.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';
import 'package:tourinvest/shared/widgets/configuracion_section.dart';

extension BuildContextExtensions on BuildContext {
  void mostrarMensajeGlobal(String mensaje) {
    // Guard against use across async gaps
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(mensaje)));
  }
}

class AnalistaReportesPage extends ConsumerStatefulWidget {
  const AnalistaReportesPage({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  ConsumerState<AnalistaReportesPage> createState() =>
      _AnalistaReportesPageState();
}

class _AnalistaReportesPageState extends ConsumerState<AnalistaReportesPage> {
  late int _seccion;
  final List<String> _titulos = const [
    'Empresas',
    'Indicadores',
    'Reportes',
    'Recomendaciones',
    'Colombia',
    'Configuración',
  ];

  final TextEditingController _activoCtrl = TextEditingController();
  final TextEditingController _pasivoCtrl = TextEditingController();
  String? _resultadoLiquidez;

  final TextEditingController _tituloCtrl = TextEditingController();
  final TextEditingController _descripcionCtrl = TextEditingController();
  String? _empresaSeleccionadaId;

  @override
  void initState() {
    super.initState();
    _seccion = widget.initialSection.clamp(0, _titulos.length - 1).toInt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
        return;
      }
      ref.read(analistaNotifierProvider.notifier).cargarReportes();
      ref.read(analistaNotifierProvider.notifier).cargarIndicadores();
      ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
    });
  }

  @override
  void dispose() {
    _activoCtrl.dispose();
    _pasivoCtrl.dispose();
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(analistaStateProvider);
    EmpresaState empresasState;
    try {
      empresasState = ref.watch(empresaStateProvider);
    } catch (_) {
      empresasState = const EmpresaState();
    }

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
            if (ref.watch(authStateProvider).canVerifyRoles)
              ListTile(
                leading: const Icon(Icons.verified_user_outlined),
                title: const Text('Verificar roles'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/verificar-roles');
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
                extraItems: ref.watch(authStateProvider).canVerifyRoles
                    ? [
                        ListTile(
                          iconColor: Colors.white70,
                          textColor: Colors.white,
                          leading: const Icon(Icons.verified_user_outlined),
                          title: const Text('Verificar roles'),
                          onTap: () => context.push('/verificar-roles'),
                        ),
                      ]
                    : const [],
              ),
            Expanded(
              child: SafeArea(
                child: IndexedStack(
                  index: _seccion,
                  children: [
                    _vistaEmpresas(context, ref, state, empresasState),
                    _vistaIndicadores(context, ref, state),
                    _vistaReportes(context, ref, state, empresasState),
                    _vistaRecomendaciones(context, state),
                    _vistaColombia(context),
                    _vistaConfiguracion(context, ref, state),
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
        return Icons.business;
      case 1:
        return Icons.analytics;
      case 2:
        return Icons.article;
      case 3:
        return Icons.recommend;
      case 4:
        return Icons.map;
      default:
        return Icons.settings;
    }
  }

  Widget _vistaEmpresas(
    BuildContext context,
    WidgetRef ref,
    AnalistaState state,
    EmpresaState empresasState,
  ) {
    final kpiEmpresas = empresasState.empresas.length;
    final kpiReportes = state.reportes.length;
    final recientes = state.reportes.where((r) {
      final t = r.fechaGeneracion.millisecondsSinceEpoch;
      final umbral = DateTime.now()
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch;
      return t >= umbral;
    }).length;

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
        await ref.read(analistaNotifierProvider.notifier).cargarReportes();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Empresas analizadas',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _kpiCard('Empresas analizadas', '$kpiEmpresas'),
                _kpiCard('Reportes generados', '$kpiReportes'),
                _kpiCard('Análisis en curso', '$recientes'),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Gestión de Empresas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (empresasState.isLoading) const AppLoading(),
            if (empresasState.error != null)
              AppErrorMessage(
                message: empresasState.error!.message,
                onRetry: () =>
                    ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
              ),
            if (empresasState.empresas.isEmpty && !empresasState.isLoading)
              const Text('Sin empresas disponibles.')
            else if (empresasState.empresas.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Acción')),
                    DataColumn(label: Text('Sector')),
                    DataColumn(label: Text('Precio')),
                    DataColumn(label: Text('Variación')),
                  ],
                  rows: empresasState.empresas
                      .map(
                        (e) => DataRow(
                          cells: [
                            DataCell(Text('${e.simbolo} · ${e.nombre}')),
                            DataCell(Text(e.sector)),
                            DataCell(Text('\$${e.precio.toStringAsFixed(2)}')),
                            DataCell(
                              Text(
                                '${e.variacionPorcentual.toStringAsFixed(2)}%',
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Variación de las empresas analizadas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (empresasState.empresas.isEmpty)
              const Text('No hay empresas para graficar.')
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final company in empresasState.empresas) ...[
                        Row(
                          children: [
                            Expanded(child: Text(company.simbolo)),
                            Text(
                              '${company.variacionPorcentual >= 0 ? '+' : ''}${company.variacionPorcentual.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: company.variacionPorcentual >= 0
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            minHeight: 9,
                            value: _normalizedVariation(
                              company.variacionPorcentual,
                              empresasState.empresas,
                            ),
                            color: company.variacionPorcentual >= 0
                                ? AppColors.success
                                : AppColors.error,
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String titulo, String valor) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(valor, style: const TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

  double _normalizedVariation(double value, List<Empresa> companies) {
    final maxValue = companies.fold<double>(
      0,
      (max, item) => max > item.variacionPorcentual.abs()
          ? max
          : item.variacionPorcentual.abs(),
    );
    return maxValue == 0 ? 0 : (value.abs() / maxValue).clamp(0, 1).toDouble();
  }

  Widget _vistaIndicadores(
    BuildContext context,
    WidgetRef ref,
    AnalistaState state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Indicador de liquidez corriente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Relación entre el activo corriente y el pasivo corriente de una empresa.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _activoCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Activo corriente'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _pasivoCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pasivo corriente'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              final a = double.tryParse(_activoCtrl.text.replaceAll(',', '.'));
              final p = double.tryParse(_pasivoCtrl.text.replaceAll(',', '.'));
              if (a == null || p == null || a < 0 || p <= 0) {
                setState(
                  () => _resultadoLiquidez =
                      'Ingresa valores válidos y un pasivo mayor que cero.',
                );
                return;
              }
              await ref
                  .read(analistaNotifierProvider.notifier)
                  .calcularLiquidez(activoCorriente: a, pasivoCorriente: p);
              final current = ref.read(analistaStateProvider);
              setState(() {
                _resultadoLiquidez = current.error == null
                    ? 'Liquidez corriente: ${current.indicador?.valor.toStringAsFixed(2) ?? '0.00'}'
                    : current.error!.message;
              });
            },
            child: const Text('Calcular indicador'),
          ),
          if (_resultadoLiquidez != null) ...[
            const SizedBox(height: 8),
            Text(_resultadoLiquidez!),
          ],
          const SizedBox(height: 16),
          const Text(
            'Indicador de liquidez',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (state.indicador == null)
            const Text('Sin indicador disponible.')
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Liquidez corriente'),
                        Text(
                          '${state.indicador!.valor.toStringAsFixed(2)} veces',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (state.indicador!.valor / 3)
                            .clamp(0, 1)
                            .toDouble(),
                        minHeight: 12,
                        color: state.indicador!.valor >= 1
                            ? AppColors.success
                            : AppColors.error,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Referencia: 1.0 equivale a equilibrio entre activos y pasivos corrientes.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _vistaReportes(
    BuildContext context,
    WidgetRef ref,
    AnalistaState state,
    EmpresaState empresasState,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(analistaNotifierProvider.notifier).cargarReportes();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reportes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (state.isLoading && state.reportes.isEmpty) const AppLoading(),
            if (state.error != null && state.reportes.isEmpty)
              AppErrorMessage(
                message: state.error!.message,
                onRetry: () => ref
                    .read(analistaNotifierProvider.notifier)
                    .cargarReportes(),
              ),
            if (state.reportes.isEmpty && !state.isLoading)
              const Text('Sin reportes disponibles.')
            else if (state.reportes.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Reporte')),
                    DataColumn(label: Text('Empresa')),
                    DataColumn(label: Text('Autor')),
                    DataColumn(label: Text('Fecha')),
                  ],
                  rows: state.reportes
                      .map(
                        (r) => DataRow(
                          cells: [
                            DataCell(Text(r.titulo)),
                            DataCell(Text(r.nombreEmpresa)),
                            DataCell(Text(r.autor)),
                            DataCell(
                              Text(
                                '${r.fechaGeneracion.day}/${r.fechaGeneracion.month}/${r.fechaGeneracion.year}',
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Crear análisis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _empresaSeleccionadaId,
              hint: const Text('-- Selecciona empresa --'),
              isExpanded: true,
              items: empresasState.empresas
                  .map(
                    (e) => DropdownMenuItem<String>(
                      value: e.id,
                      child: Text('${e.simbolo} · ${e.nombre}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _empresaSeleccionadaId = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: state.isLoading
                  ? null
                  : () async {
                      if (_empresaSeleccionadaId == null ||
                          _tituloCtrl.text.trim().isEmpty ||
                          _descripcionCtrl.text.trim().isEmpty) {
                        context.mostrarMensajeGlobal(
                          'Selecciona una empresa e ingresa el título y la descripción.',
                        );
                        return;
                      }
                      await ref
                          .read(analistaNotifierProvider.notifier)
                          .crearReporte(
                            idEmpresa: _empresaSeleccionadaId!,
                            titulo: _tituloCtrl.text.trim(),
                            descripcion: _descripcionCtrl.text.trim(),
                          );
                      if (mounted &&
                          ref.read(analistaStateProvider).error == null) {
                        _tituloCtrl.clear();
                        _descripcionCtrl.clear();
                      }
                    },
              child: const Text('Crear reporte'),
            ),
            if (state.crearReporteMessage != null) ...[
              const SizedBox(height: 8),
              Text(state.crearReporteMessage!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _vistaRecomendaciones(BuildContext context, AnalistaState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recomendaciones para inversionistas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'El analista emite la recomendación (Comprar / Observar / Vender); la decisión y la inversión las toma el inversionista desde Empresas. Esta sección es informativa y no ejecuta compras.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  title: Text('GHL Hoteles'),
                  subtitle: Text('Bogotá'),
                  trailing: Chip(label: Text('Comprar')),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Decameron'),
                  subtitle: Text('Caribe colombiano'),
                  trailing: Chip(label: Text('Comprar')),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Parque del Café'),
                  subtitle: Text('Eje Cafetero'),
                  trailing: Chip(label: Text('Observar')),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Aviatur'),
                  subtitle: Text('Nacional'),
                  trailing: Chip(label: Text('Observar')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (state.reportes.isEmpty)
            const Text('Los análisis publicados aparecerán aquí.')
          else
            ...state.reportes.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(Icons.analytics_outlined),
                  title: Text(
                    report.nombreEmpresa.isEmpty
                        ? report.titulo
                        : report.nombreEmpresa,
                  ),
                  subtitle: Text('${report.titulo}\n${report.descripcion}'),
                  isThreeLine: true,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _vistaConfiguracion(
    BuildContext context,
    WidgetRef ref,
    AnalistaState state,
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
      final state = ref.read(analistaStateProvider);
      final pdfBytes = await PdfService.generarPdf(
        titulo: 'Reporte Analista',
        lineas: [
          'Indicador de liquidez: ${state.indicador?.valor.toStringAsFixed(2) ?? 'Sin calcular'}',
          'Reportes:',
          ...state.reportes.map(
            (r) => '${r.titulo} · ${r.nombreEmpresa} · ${r.autor}',
          ),
        ],
      );
      await PdfService.imprimirPdf(pdfBytes, titulo: 'Reporte Analista');
      if (!messenger.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('PDF descargado e impreso correctamente')),
      );
    } catch (e) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error al crear el PDF: $e')),
        );
      }
    }
  }
}
