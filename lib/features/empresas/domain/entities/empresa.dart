/// Entidad de dominio: una empresa del catálogo (contrato /empresas).
class Empresa {
  const Empresa({
    required this.id,
    required this.nombre,
    required this.simbolo,
    required this.sector,
    required this.pais,
    required this.precio,
    required this.variacionPorcentual,
  });

  final String id;
  final String nombre;
  final String simbolo;
  final String sector;
  final String pais;
  final double precio;
  final double variacionPorcentual;

  bool get variacionPositiva => variacionPorcentual >= 0;

  /// Convierte un documento de Firestore a entidad Empresa.
  factory Empresa.fromFirestore(String id, Map<String, dynamic> data) =>
      Empresa(
        id: id.isNotEmpty ? id : (data['id']?.toString() ?? ''),
        nombre: _asString(data['nombre'], fallback: 'Empresa sin nombre'),
        simbolo: _asString(data['simbolo'], fallback: '—'),
        sector: _asString(data['sector'], fallback: 'Sin sector'),
        pais: _asString(data['pais'], fallback: 'Colombia'),
        precio: _asDouble(
          data['precio'] ?? data['precioActual'] ?? data['precio_actual'],
        ),
        variacionPorcentual: _asDouble(
          data['variacionPorcentual'] ??
              data['variacion'] ??
              data['variacion_porcentual'],
        ),
      );

  static String _asString(Object? value, {required String fallback}) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  /// Acepta tanto valores numéricos de Firestore como textos que provienen de
  /// la importación SQL (por ejemplo `"12500.50"` o `"12.500,50"`).
  static double _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value == null) return 0;

    var normalized = value.toString().trim().replaceAll(
      RegExp(r'[^0-9,.-]'),
      '',
    );
    if (normalized.isEmpty) return 0;
    final comma = normalized.lastIndexOf(',');
    final dot = normalized.lastIndexOf('.');
    if (comma >= 0 && dot >= 0) {
      if (comma > dot) {
        normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = normalized.replaceAll(',', '');
      }
    } else if (comma >= 0) {
      final decimals = normalized.length - comma - 1;
      normalized = decimals > 0 && decimals <= 2
          ? normalized.replaceAll(',', '.')
          : normalized.replaceAll(',', '');
    } else if (dot >= 0 && normalized.length - dot - 1 > 2) {
      normalized = normalized.replaceAll('.', '');
    }
    return double.tryParse(normalized) ?? 0;
  }

  /// Convierte la entidad Empresa a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'nombre': nombre,
    'simbolo': simbolo,
    'sector': sector,
    'pais': pais,
    'precio': precio,
    'variacionPorcentual': variacionPorcentual,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Empresa && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
