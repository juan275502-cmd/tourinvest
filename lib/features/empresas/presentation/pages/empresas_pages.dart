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
            ? const Center(child: Text('Sin empresas disponibles.'))
            : ListView.builder(
                itemCount: state.empresas.length,
                itemBuilder: (_, i) {
                  final company = state.empresas[i];
                  return ListTile(
                    title: Text(company.nombre),
                    subtitle: Text('${company.simbolo} · ${company.sector}'),
                    trailing: Text('\$${company.precio.toStringAsFixed(2)}'),
                    onTap: () => context.push('/empresas/${company.id}'),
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

  Widget _detalle(BuildContext context, Empresa company) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          company.nombre,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('${company.simbolo} · ${company.sector} · ${company.pais}'),
        const SizedBox(height: 16),
        Text('Precio de referencia: \$${company.precio.toStringAsFixed(2)}'),
        Text('Variación: ${company.variacionPorcentual.toStringAsFixed(2)}%'),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => context.pop(),
          child: const Text('Volver'),
        ),
      ],
    ),
  );
}
