import 'package:material_ui/material_ui.dart';
import 'package:tourinvest/features/colombia/data/colombia_api.dart';

/// Explorador de departamentos, municipios y atractivos turísticos.
class ColombiaExplorer extends StatefulWidget {
  const ColombiaExplorer({super.key});

  @override
  State<ColombiaExplorer> createState() => _ColombiaExplorerState();
}

class _ColombiaExplorerState extends State<ColombiaExplorer> {
  final _api = ColombiaApi();
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _cities = [];
  List<Map<String, dynamic>> _attractions = [];
  int? _departmentId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final departments = await _api.departments();
      if (!mounted) return;
      setState(() {
        _departments = departments;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No fue posible cargar los departamentos. Intenta de nuevo.';
      });
    }
  }

  Future<void> _selectDepartment(int? id) async {
    if (id == null) return;
    setState(() {
      _departmentId = id;
      _cities = [];
      _attractions = [];
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.cities(id),
        _api.attractions(id),
      ]);
      if (!mounted) return;
      setState(() {
        _cities = results[0];
        _attractions = results[1];
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No fue posible cargar los destinos de este departamento.';
      });
    }
  }

  String _value(
    Map<String, dynamic> item,
    List<String> keys, [
    String fallback = '',
  ]) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _departments.indexWhere(
      (d) => d['id'] == _departmentId,
    );
    final selected = selectedIndex < 0 ? null : _departments[selectedIndex];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Explora Colombia',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Departamentos, municipios y atractivos turísticos desde API Colombia.',
        ),
        const SizedBox(height: 16),
        if (_departments.isNotEmpty)
          DropdownButtonFormField<int>(
            initialValue: _departmentId,
            decoration: const InputDecoration(labelText: 'Departamento'),
            items: _departments
                .map(
                  (d) => DropdownMenuItem<int>(
                    value: (d['id'] as num?)?.toInt(),
                    child: Text(_value(d, ['name'], 'Departamento')),
                  ),
                )
                .where((item) => item.value != null)
                .toList(),
            onChanged: _selectDepartment,
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_error != null) ...[
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton.icon(
            onPressed: _departmentId == null
                ? _loadDepartments
                : () => _selectDepartment(_departmentId),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
        if (!_loading && selected != null) ...[
          const SizedBox(height: 16),
          Text(
            _value(selected, ['name']),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            'Región: ${_value(selected, ['region', 'regionName'], 'No disponible')}',
          ),
          if (selected['population'] != null)
            Text('Población: ${selected['population']}'),
          if (selected['surface'] != null)
            Text('Superficie: ${selected['surface']} km²'),
          const SizedBox(height: 16),
          Text(
            'Municipios (${_cities.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (_cities.isEmpty)
            const ListTile(title: Text('Sin municipios disponibles'))
          else
            ..._cities.map(
              (city) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_city),
                title: Text(_value(city, ['name'], 'Municipio')),
                subtitle: Text(_value(city, ['description'], '')),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Atractivos turísticos (${_attractions.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (_attractions.isEmpty)
            const ListTile(
              title: Text(
                'No hay atractivos registrados para este departamento',
              ),
            )
          else
            ..._attractions.map(
              (place) => Card(
                child: ListTile(
                  leading: const Icon(Icons.attractions),
                  title: Text(_value(place, ['name'], 'Atractivo turístico')),
                  subtitle: Text(
                    _value(place, ['description', 'cityName'], ''),
                  ),
                  isThreeLine: _value(place, ['description']).length > 80,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
