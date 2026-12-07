import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/empresas/presentation/state/empresa_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';

class EmpresasListPage extends ConsumerStatefulWidget {
  const EmpresasListPage({super.key});

  @override
  ConsumerState<EmpresasListPage> createState() => _EmpresasListPageState();
}

class _EmpresasListPageState extends ConsumerState<EmpresasListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(empresaNotifierProvider.notifier).cargarEmpresas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(empresaStateProvider);
    final side = ((MediaQuery.sizeOf(context).width - 900) / 2).clamp(
      16.0,
      double.infinity,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Empresas')),
      body: SafeArea(
        child: state.isLoading && state.empresas.isEmpty
            ? const AppLoading()
            : state.error != null && state.empresas.isEmpty
            ? AppErrorMessage(
                message: state.error!.message,
                onRetry: () =>
                    ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
              )
            : state.empresas.isEmpty
            ? _EmptyCompaniesState()
            : ListView.separated(
                padding: EdgeInsets.fromLTRB(side, 12, side, 88),
                itemCount: state.empresas.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final company = state.empresas[i];
                  final colors = Theme.of(context).colorScheme;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colors.primary.withValues(alpha: .12),
                        child: Text(
                          company.simbolo.isEmpty
                              ? 'E'
                              : company.simbolo.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: Text(
                        company.nombre,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('${company.simbolo} · ${company.sector}'),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${company.precio.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: colors.onSurfaceVariant,
                            size: 18,
                          ),
                        ],
                      ),
                      onTap: () => context.push('/empresas/${company.id}'),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Actualizar',
        onPressed: () =>
            ref.read(empresaNotifierProvider.notifier).cargarEmpresas(),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

class EmpresaDetallePage extends ConsumerStatefulWidget {
  const EmpresaDetallePage({super.key, required this.id});
  final String id;

  @override
  ConsumerState<EmpresaDetallePage> createState() => _EmpresaDetallePageState();
}

class _EmpresaDetallePageState extends ConsumerState<EmpresaDetallePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(empresaNotifierProvider.notifier).cargarEmpresa(widget.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(empresaStateProvider);
    final company = state.empresaSeleccionada?.id == widget.id
        ? state.empresaSeleccionada
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle empresa')),
      body: SafeArea(
        child: state.isLoading
            ? const AppLoading()
            : state.error != null
            ? AppErrorMessage(
                message: state.error!.message,
                onRetry: () => ref
                    .read(empresaNotifierProvider.notifier)
                    .cargarEmpresa(widget.id),
              )
            : company == null
            ? const Center(child: Text('Empresa no encontrada.'))
            : _detalle(context, company),
      ),
    );
  }

  Widget _detalle(
    BuildContext context,
    Empresa company,
  ) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(
      horizontal: ((MediaQuery.sizeOf(context).width - 720) / 2).clamp(
        20.0,
        double.infinity,
      ),
      vertical: 20,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${company.simbolo} · ${company.sector} · ${company.pais}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Divider(height: 28),
                Text(
                  'Precio de referencia',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${company.precio.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Variación: ${company.variacionPorcentual.toStringAsFixed(2)}%',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: company.variacionPorcentual >= 0
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Volver'),
        ),
      ],
    ),
  );
}

class _EmptyCompaniesState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.business_outlined,
              size: 56,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Sin empresas disponibles.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Cuando haya empresas registradas, aparecerán en esta sección.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
