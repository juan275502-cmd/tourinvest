import 'package:cloud_firestore/cloud_firestore.dart';

/// Entidad de dominio: un reporte generado por el analista.
class Reporte {
  const Reporte({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.nombreEmpresa,
    required this.autor,
    required this.fechaGeneracion,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final String nombreEmpresa;
  final String autor;
  final DateTime fechaGeneracion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Reporte && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  /// Convierte un documento de Firestore a entidad Reporte.
  factory Reporte.fromFirestore(String id, Map<String, dynamic> data) =>
      Reporte(
        id: id,
        titulo: data['titulo'] as String? ?? '',
        descripcion: data['descripcion'] as String? ?? '',
        nombreEmpresa: data['nombreEmpresa'] as String? ?? '',
        autor: data['autor'] as String? ?? '',
        fechaGeneracion:
            (data['fechaGeneracion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

/// Entidad de dominio: indicador de liquidez corriente.
class IndicadorLiquidez {
  const IndicadorLiquidez({required this.valor});

  final double valor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IndicadorLiquidez &&
          runtimeType == other.runtimeType &&
          valor == other.valor;

  @override
  int get hashCode => valor.hashCode;

  /// Convierte un documento de Firestore a entidad IndicadorLiquidez.
  factory IndicadorLiquidez.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) => IndicadorLiquidez(valor: (data['valor'] as num?)?.toDouble() ?? 0.0);
}
