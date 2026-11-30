import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/network/pdf_service.dart';
import 'package:tourinvest/features/colombia/presentation/widgets/colombia_explorer.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/features/inversionista/presentation/state/inversionista_notifier.dart';
import 'package:tourinvest/shared/widgets/configuracion_section.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';

/// Panel del inversionista. Los datos financieros pertenecen a Firebase;
/// ColombiaExplorer consulta API Colombia para destinos turísticos.
class InversionistaHomePage extends ConsumerStatefulWidget {
  const InversionistaHomePage({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  ConsumerState<InversionistaHomePage> createState() =>
      _InversionistaHomePageState();
}

class _InversionistaHomePageState extends ConsumerState<InversionistaHomePage> {
  late int _section;
  final _titles = const [
    'Portafolio',
    'Alertas',
    'Noticias',
    'Empresas',
    'Colombia',
    'Configuración',
  ];
  final _priceController = TextEditingController();
  String? _selectedCompanyId;
  String _portfolioChartType = 'Anillo';

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection.clamp(0, _titles.length - 1).toInt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(inversionistaNotifierProvider.notifier).cargarResumen();
      ref.read(inversionistaNotifierProvider.notifier).cargarPortafolio();
      ref.read(inversionistaNotifierProvider.notifier).cargarAlertas();
      ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final investor = ref.watch(inversionistaStateProvider);
    final companies = ref.watch(empresaStateProvider);
    final content = switch (_section) {
      0 => _portfolio(investor),
      1 => _alerts(investor, companies.empresas),
      2 => _news(),
      3 => _companies(
        companies.empresas,
        companies.isLoading,
        companies.error?.message,
      ),
      4 => const ColombiaExplorer(),
      _ => ConfiguracionSection(
        nombreUsuario:
            ref.watch(authStateProvider).user?.nombre1 ??
            investor.resumen?.nombreUsuario ??
            '-',
        onDescargarPdf: _descargarReporte,
      ),
    };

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
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  '${user.nombre1} · ${user.rol}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'TourInvest',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            for (var i = 0; i < _titles.length; i++)
              ListTile(
                leading: Icon(_icons[i]),
                title: Text(_titles[i]),
                selected: _section == i,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _section = i);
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
              title: const Text('Cerrar sesión'),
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
                titles: _titles,
                icons: _icons,
                selectedIndex: _section,
                onSelected: (index) => setState(() => _section = index),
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
            Expanded(child: SafeArea(child: content)),
          ],
        ),
      ),
    );
  }

  static const _icons = [
    Icons.account_balance_wallet,
    Icons.notifications_active,
    Icons.newspaper,
    Icons.business,
    Icons.map,
    Icons.settings,
  ];

  Future<void> _reload() async {
    await Future.wait([
      ref.read(inversionistaNotifierProvider.notifier).cargarResumen(),
      ref.read(inversionistaNotifierProvider.notifier).cargarPortafolio(),
      ref.read(inversionistaNotifierProvider.notifier).cargarAlertas(),
      ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
    ]);
  }

  Widget _portfolio(InversionistaState state) {
    if (state.isLoading && state.resumen == null && state.portafolio.isEmpty) {
      return const AppLoading();
    }
    if (state.error != null &&
        state.resumen == null &&
        state.portafolio.isEmpty) {
      return AppErrorMessage(message: state.error!.message, onRetry: _reload);
    }
    final summary = state.resumen;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Mi Portafolio',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Hola, ${summary?.nombreUsuario ?? ref.watch(authStateProvider).user?.nombre1 ?? 'inversionista'}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: width,
                    child: _metric(
                      'Valor del portafolio',
                      _money(summary?.valorTotal ?? 0),
                      Icons.account_balance_wallet,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _metric(
                      'Total invertido',
                      _money(summary?.totalInvertido ?? 0),
                      Icons.savings_outlined,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _metric(
                      'Rendimiento',
                      '${(summary?.rendimientoTotalPorcentual ?? 0).toStringAsFixed(2)}%',
                      Icons.trending_up,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _metric(
                      'Alertas activas',
                      '${state.alertas.where((a) => a.activa).length}',
                      Icons.notifications_active_outlined,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text('Mis posiciones', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (state.portafolio.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Aún no tienes posiciones en tu portafolio.'),
              ),
            ),
          ...state.portafolio.map(
            (p) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.trending_up)),
                title: Text('${p.nombreEmpresa} (${p.simbolo})'),
                subtitle: Text(
                  '${p.cantidad} unidades · compra ${_money(p.precioCompra)} · actual ${_money(p.precioActual)}',
                ),
                trailing: Text(_money(p.valorActual)),
              ),
            ),
          ),
          if (state.portafolio.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Composición del portafolio',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _portfolioChartType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de gráfica',
                      ),
                      items: const ['Anillo', 'Barras', 'Línea']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _portfolioChartType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_portfolioChartType == 'Barras')
                      for (final position in state.portafolio) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${position.nombreEmpresa} (${position.simbolo})',
                              ),
                            ),
                            Text(
                              _money(position.valorActual),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            minHeight: 10,
                            value: summary != null && summary.valorTotal > 0
                                ? (position.valorActual / summary.valorTotal)
                                      .clamp(0, 1)
                                      .toDouble()
                                : 0,
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    if (_portfolioChartType != 'Barras')
                      SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: PortfolioChartPainter(
                            values: state.portafolio
                                .map((p) => p.valorActual)
                                .toList(),
                            colors: PortfolioChartPainter.palette,
                            donut: _portfolioChartType == 'Anillo',
                            axisColor: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (_portfolioChartType == 'Anillo') ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < state.portafolio.length; i++)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color:
                                        PortfolioChartPainter.palette[i %
                                            PortfolioChartPainter
                                                .palette
                                                .length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(state.portafolio[i].simbolo),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                state.error!.message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _news() {
    const news = [
      (
        'Turismo receptivo',
        'Colombia proyecta crecimiento del turismo receptivo para el próximo trimestre, impulsado por la temporada alta en el Caribe y el Eje Cafetero.',
        '▲ Tendencia positiva',
        true,
      ),
      (
        'Aerolíneas',
        'Satena y otras aerolíneas regionales refuerzan rutas que conectan destinos turísticos del interior del país.',
        '▲ Oportunidad',
        true,
      ),
      (
        'Hoteles',
        'GHL Hoteles reporta ocupación récord en Bogotá y la costa; analistas revisan su precio objetivo.',
        '▼ Volatilidad',
        false,
      ),
    ];
    const headlines = [
      (
        '2026-08-25',
        'Turismo receptivo crece y arrastra al sector hotelero colombiano',
        'Portafolio',
      ),
      (
        '2026-08-24',
        'Nuevas rutas aéreas regionales impulsan la demanda de paquetes turísticos',
        'El Tiempo',
      ),
      (
        '2026-08-22',
        'Decameron anuncia expansión en la costa Caribe colombiana',
        'La República',
      ),
      (
        '2026-08-20',
        'Aviatur suma alianzas para pagos digitales en destinos del país',
        'Forbes',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Noticias del sector',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth < 700
                ? constraints.maxWidth
                : (constraints.maxWidth - 24) / 3;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final item in news)
                  SizedBox(
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(item.$2),
                            const SizedBox(height: 12),
                            Text(
                              item.$3,
                              style: TextStyle(
                                color: item.$4
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Titulares destacados',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < headlines.length; i++) ...[
                ListTile(
                  title: Text(headlines[i].$2),
                  subtitle: Text('${headlines[i].$1} · ${headlines[i].$3}'),
                  leading: const Icon(Icons.article_outlined),
                ),
                if (i < headlines.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _alerts(InversionistaState state, List<Empresa> companies) {
    final activeCompanies = companies;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Alertas de precio',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        if (activeCompanies.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: activeCompanies.any((c) => c.id == _selectedCompanyId)
                ? _selectedCompanyId
                : null,
            decoration: const InputDecoration(labelText: 'Empresa'),
            items: activeCompanies
                .map(
                  (c) => DropdownMenuItem(
                    value: c.id,
                    child: Text('${c.nombre} · ${c.simbolo}'),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedCompanyId = value),
          )
        else
          const Text('No hay empresas disponibles para crear alertas.'),
        const SizedBox(height: 8),
        TextField(
          controller: _priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Precio objetivo',
            prefixText: '\$',
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: state.isLoading || _selectedCompanyId == null
              ? null
              : () async {
                  final price = double.tryParse(
                    _priceController.text.replaceAll(',', '.'),
                  );
                  final selectedIndex = activeCompanies.indexWhere(
                    (c) => c.id == _selectedCompanyId,
                  );
                  final selected = selectedIndex < 0
                      ? null
                      : activeCompanies[selectedIndex];
                  if (price == null || price <= 0 || selected == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Selecciona una empresa e ingresa un precio válido.',
                        ),
                      ),
                    );
                    return;
                  }
                  await ref
                      .read(inversionistaNotifierProvider.notifier)
                      .crearAlerta(
                        idAccion: selected.id,
                        simbolo: selected.simbolo,
                        precioObjetivo: price,
                      );
                  if (mounted &&
                      ref.read(inversionistaStateProvider).error == null) {
                    _priceController.clear();
                  }
                },
          icon: const Icon(Icons.add_alert),
          label: const Text('Crear alerta'),
        ),
        const SizedBox(height: 20),
        Text('Mis alertas', style: Theme.of(context).textTheme.titleLarge),
        if (state.alertas.isEmpty)
          const Card(
            child: ListTile(title: Text('No tienes alertas de precio.')),
          ),
        ...state.alertas.map(
          (alert) => Card(
            child: ListTile(
              leading: Icon(
                alert.activa
                    ? Icons.notifications_active
                    : Icons.notifications_off,
              ),
              title: Text('${alert.simbolo} · ${_money(alert.precioObjetivo)}'),
              subtitle: Text(alert.activa ? 'Activa' : 'Cancelada'),
              trailing: alert.activa
                  ? IconButton(
                      tooltip: 'Cancelar alerta',
                      icon: const Icon(Icons.cancel_outlined),
                      onPressed: () => ref
                          .read(inversionistaNotifierProvider.notifier)
                          .cancelarAlerta(alert.id),
                    )
                  : null,
            ),
          ),
        ),
        if (state.error != null)
          Text(
            state.error!.message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }

  Widget _companies(List<Empresa> companies, bool loading, String? error) {
    if (loading && companies.isEmpty) return const AppLoading();
    if (error != null && companies.isEmpty) {
      return AppErrorMessage(
        message: error,
        onRetry: () =>
            ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
      );
    }
    if (companies.isEmpty) {
      return const Center(
        child: Text('El catálogo de empresas aún está vacío.'),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Empresas disponibles',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        ...companies.map(
          (c) => Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.business)),
              title: Text(c.nombre),
              subtitle: Text('${c.simbolo} · ${c.sector}'),
              trailing: Text(_money(c.precio)),
              onTap: () => _buyCompany(c),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Toca una empresa para registrar una inversión en tu portafolio.',
          ),
        ),
      ],
    );
  }

  Future<void> _buyCompany(Empresa company) async {
    final quantityController = TextEditingController(text: '1');
    try {
      final quantity = await showDialog<int>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Invertir en ${company.nombre}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Precio registrado: ${_money(company.precio)}'),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad de unidades',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                int.tryParse(quantityController.text),
              ),
              child: const Text('Registrar'),
            ),
          ],
        ),
      );
      if (quantity == null) return;
      if (quantity <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('La cantidad debe ser mayor que cero.'),
            ),
          );
        }
        return;
      }
      await ref
          .read(inversionistaNotifierProvider.notifier)
          .invertir(company, quantity);
      if (!mounted) return;
      final error = ref.read(inversionistaStateProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error?.message ?? 'Inversión registrada.')),
      );
    } finally {
      quantityController.dispose();
    }
  }

  Future<void> _descargarReporte() async {
    final state = ref.read(inversionistaStateProvider);
    try {
      final bytes = await PdfService.generarPdf(
        titulo: 'Reporte Inversionista',
        lineas: [
          'Valor actual: ${_money(state.resumen?.valorTotal ?? 0)}',
          'Total invertido: ${_money(state.resumen?.totalInvertido ?? 0)}',
          'Rendimiento: ${(state.resumen?.rendimientoTotalPorcentual ?? 0).toStringAsFixed(2)}%',
          'Posiciones:',
          ...state.portafolio.map(
            (p) =>
                '${p.nombreEmpresa} (${p.simbolo}), ${p.cantidad} unidades, ${_money(p.valorActual)}',
          ),
          'Alertas activas: ${state.alertas.where((a) => a.activa).length}',
        ],
      );
      if (!mounted) return;
      await PdfService.imprimirPdf(bytes, titulo: 'Reporte Inversionista');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo generar el reporte: $e')),
        );
      }
    }
  }

  Widget _metric(String title, String value, IconData icon) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.success, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    ),
  );
  String _money(double value) => '\$${value.toStringAsFixed(2)}';
}

class PortfolioChartPainter extends CustomPainter {
  const PortfolioChartPainter({
    required this.values,
    required this.colors,
    required this.donut,
    required this.axisColor,
  });

  static const palette = [
    AppColors.primary,
    AppColors.success,
    AppColors.accent,
    Color(0xFF4A90A4),
    Color(0xFF8E6CB3),
    Color(0xFFE07A5F),
  ];
  final List<double> values;
  final List<Color> colors;
  final bool donut;
  final Color axisColor;

  @override
  void paint(Canvas canvas, Size size) {
    final positive = values.map((value) => value < 0 ? 0.0 : value).toList();
    final total = positive.fold<double>(0, (sum, value) => sum + value);
    if (positive.isEmpty || total <= 0) return;
    if (donut) {
      final side = size.height < size.width ? size.height : size.width;
      final rect = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: side * .72,
        height: side * .72,
      );
      var start = -1.57079632679;
      for (var i = 0; i < positive.length; i++) {
        final sweep = positive[i] / total * 6.28318530718;
        canvas.drawArc(
          rect,
          start,
          sweep,
          false,
          Paint()
            ..color = colors[i % colors.length]
            ..style = PaintingStyle.stroke
            ..strokeWidth = side * .16
            ..strokeCap = StrokeCap.butt,
        );
        start += sweep;
      }
      return;
    }
    final left = 18.0,
        right = size.width - 18,
        top = 18.0,
        bottom = size.height - 18;
    final axis = Paint()
      ..color = axisColor.withValues(alpha: .7)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axis);
    if (positive.length == 1) {
      final point = Offset((left + right) / 2, bottom - (bottom - top) * .5);
      canvas.drawCircle(point, 5, Paint()..color = colors.first);
      return;
    }
    final maxValue = positive.reduce((a, b) => a > b ? a : b);
    final path = Path();
    for (var i = 0; i < positive.length; i++) {
      final x = left + (right - left) * i / (positive.length - 1);
      final y = bottom - (bottom - top) * (positive[i] / maxValue);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(
        Offset(x, y),
        4,
        Paint()..color = colors[i % colors.length],
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant PortfolioChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.donut != donut ||
      oldDelegate.axisColor != axisColor;
}
