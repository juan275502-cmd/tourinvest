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
  Map<String, dynamic>? _detail;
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
      _detail = null;
      _loading = true;
      _error = null;
    });
    try {
      final detailFuture = _api
          .department(id)
          .then<Map<String, dynamic>?>((d) => d, onError: (_) => null);
      final results = await Future.wait([
        _api.cities(id),
        _api.attractions(id),
      ]);
      final detail = await detailFuture;
      if (!mounted) return;
      setState(() {
        _cities = results[0];
        _attractions = results[1];
        _detail = detail;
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

  static const _regions = {
    1: 'Caribe',
    2: 'Pacífica',
    3: 'Orinoquía',
    4: 'Amazónica',
    5: 'Andina',
    6: 'Insular',
  };

  String _clean(String s) =>
      s.replaceAll(RegExp(r'(\d+\u200B)+'), '').replaceAll('\u200B', '').trim();

  String _text(Object? v) {
    final raw = v is Map ? (v['name'] ?? '') : (v ?? '');
    return _clean(raw.toString());
  }

  String _number(Object? v) {
    if (v is! num) return _text(v);
    return v.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
  }

  String _region(Map<String, dynamic> d) {
    final byName = _text(d['region'] ?? d['regionName']);
    if (byName.isNotEmpty) return byName;
    return _regions[(d['regionId'] as num?)?.toInt()] ?? '';
  }

  String _capital(Map<String, dynamic> d) {
    final cap = d['cityCapital'];
    // La API tiene capitales mal asignadas (p. ej. Quindío): se omiten.
    if (cap is Map &&
        cap['departmentId'] != null &&
        cap['departmentId'] != d['id']) {
      return '';
    }
    return _text(cap);
  }

  List<String> _images(Map<String, dynamic> item) {
    final raw = item['images'] ?? item['image'];
    final list = raw is List ? raw : (raw == null ? const [] : [raw]);
    return list
        .map((e) => e is Map ? (e['url'] ?? e['imageUrl']) : e)
        .map((e) => e?.toString() ?? '')
        .where((u) => u.startsWith('http'))
        .toList();
  }

  Widget _chip(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Chip(avatar: Icon(icon, size: 16), label: Text('$label: $value'));
  }

  String _citySubtitle(Map<String, dynamic> c) {
    final description = _text(c['description']);
    if (description.isNotEmpty) return description;
    final pop = _number(c['population']);
    return pop.isEmpty ? '' : 'Población: $pop';
  }

  Widget _attractionCard(Map<String, dynamic> place) {
    final images = _images(place);
    final name = _text(place['name']);
    final city = _text(place['city'] ?? place['cityName']);
    final description = _text(place['description']);
    final subtitle = [
      if (city.isNotEmpty) city,
      if (description.isNotEmpty) description,
    ].join('\n');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (images.isNotEmpty)
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Image.network(
                images.first,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0x11000000),
                  child: Center(
                    child: Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
            ),
          ListTile(
            title: Text(name.isEmpty ? 'Atractivo turístico' : name),
            subtitle: subtitle.isEmpty ? null : Text(subtitle),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _departments.indexWhere(
      (d) => d['id'] == _departmentId,
    );
    final selected = selectedIndex < 0
        ? null
        : <String, dynamic>{
            ..._departments[selectedIndex],
            ...?_detail?..removeWhere((_, v) => v == null),
          };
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
          if (_text(selected['description']).isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_text(selected['description'])),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(Icons.public, 'Región', _region(selected)),
              _chip(Icons.apartment, 'Capital', _capital(selected)),
              _chip(Icons.apartment, 'Capital', _text(selected['cityCapital'])),
              _chip(Icons.groups, 'Población', _number(selected['population'])),
              _chip(
                Icons.landscape,
                'Superficie',
                _number(selected['surface']).isEmpty
                    ? ''
                    : '${_number(selected['surface'])} km²',
              ),
              _chip(Icons.phone, 'Prefijo', _text(selected['phonePrefix'])),
            ],
          ),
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
                subtitle: _citySubtitle(city).isEmpty
                    ? null
                    : Text(_citySubtitle(city)),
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
            ..._attractions.map(_attractionCard),
        ],
      ],
    );
  }
}
