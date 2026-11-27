import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';

/// DTO de respuesta del resumen del portafolio (contrato /inversionista/resumen).
class PortfolioSummaryResponse {
  const PortfolioSummaryResponse({
    required this.nombreUsuario,
    required this.valorTotal,
    required this.totalInvertido,
    required this.rendimientoTotalPorcentual,
    required this.posiciones,
    required this.alertasActivas,
  });

  final String nombreUsuario;
  final double valorTotal;
  final double totalInvertido;
  final double rendimientoTotalPorcentual;
  final List<PosicionDTO> posiciones;
  final List<AlertaResumenDTO> alertasActivas;

  factory PortfolioSummaryResponse.fromJson(Map<String, dynamic> json) =>
      PortfolioSummaryResponse(
        nombreUsuario: json['nombreUsuario'] as String,
        valorTotal: (json['valorTotal'] as num).toDouble(),
        totalInvertido: (json['totalInvertido'] as num).toDouble(),
        rendimientoTotalPorcentual: (json['rendimientoTotalPorcentual'] as num)
            .toDouble(),
        posiciones: (json['posiciones'] as List<dynamic>)
            .map((e) => PosicionDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        alertasActivas: (json['alertasActivas'] as List<dynamic>)
            .map((e) => AlertaResumenDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  PortfolioSummary toEntity() => PortfolioSummary(
    nombreUsuario: nombreUsuario,
    valorTotal: valorTotal,
    totalInvertido: totalInvertido,
    rendimientoTotalPorcentual: rendimientoTotalPorcentual,
    posiciones: posiciones.map((p) => p.toEntity()).toList(),
    alertasActivas: alertasActivas.map((a) => a.toEntity()).toList(),
  );
}

/// DTO de solicitud de inversión (contrato POST /inversionista/portafolio/inversiones).
class InversionRequest {
  const InversionRequest({required this.idAccion, required this.cantidad});

  final String idAccion;
  final int cantidad;

  Map<String, dynamic> toJson() => {'idAccion': idAccion, 'cantidad': cantidad};
}

/// DTO de una posición de portafolio.
class PosicionDTO {
  const PosicionDTO({
    required this.nombreEmpresa,
    required this.simbolo,
    required this.cantidad,
    required this.precioCompra,
    required this.precioActual,
    required this.valorActual,
    this.rendimientoPorcentual,
  });

  final String nombreEmpresa;
  final String simbolo;
  final int cantidad;
  final double precioCompra;
  final double precioActual;
  final double valorActual;
  final double? rendimientoPorcentual;

  factory PosicionDTO.fromJson(Map<String, dynamic> json) => PosicionDTO(
    nombreEmpresa: json['nombreEmpresa'] as String,
    simbolo: json['simbolo'] as String,
    cantidad: json['cantidad'] as int,
    precioCompra: (json['precioCompra'] as num).toDouble(),
    precioActual: (json['precioActual'] as num).toDouble(),
    valorActual: (json['valorActual'] as num).toDouble(),
    rendimientoPorcentual: json['rendimientoPorcentual'] != null
        ? (json['rendimientoPorcentual'] as num).toDouble()
        : null,
  );

  Position toEntity() => Position(
    nombreEmpresa: nombreEmpresa,
    simbolo: simbolo,
    cantidad: cantidad,
    precioCompra: precioCompra,
    precioActual: precioActual,
    valorActual: valorActual,
    rendimientoPorcentual: rendimientoPorcentual,
  );
}

/// DTO de solicitud de alerta (contrato POST /inversionista/alertas).
class AlertaRequest {
  const AlertaRequest({
    required this.idAccion,
    required this.precioObjetivo,
    this.simbolo = '',
  });

  final String idAccion;
  final double precioObjetivo;
  final String simbolo;

  Map<String, dynamic> toJson() => {
    'idAccion': idAccion,
    'precioObjetivo': precioObjetivo,
  };

  Map<String, dynamic> toFirestore() => {
    'idAccion': idAccion,
    'precioObjetivo': precioObjetivo,
    'simbolo': simbolo,
    'empresa': simbolo,
    'tipo': 'Activa',
    'activa': true,
  };
}

/// DTO de una alerta de precio (contrato GET/POST /inversionista/alertas).
class AlertaResumenDTO {
  const AlertaResumenDTO({
    required this.idAlerta,
    required this.simbolo,
    required this.precioObjetivo,
    required this.precioActual,
    required this.estado,
  });

  final String idAlerta;
  final String simbolo;
  final double precioObjetivo;
  final double precioActual;
  final String estado; // 'Activa' | 'Cancelada'

  factory AlertaResumenDTO.fromJson(Map<String, dynamic> json) =>
      AlertaResumenDTO(
        idAlerta: json['idAlerta'].toString(),
        simbolo: json['simbolo'] as String,
        precioObjetivo: (json['precioObjetivo'] as num).toDouble(),
        precioActual: (json['precioActual'] as num).toDouble(),
        estado: json['estado'] as String,
      );

  Alert toEntity() => Alert(
    id: idAlerta,
    empresa: simbolo,
    simbolo: simbolo,
    tipo: estado,
    precioObjetivo: precioObjetivo,
    activa: estado.toLowerCase() == 'activa',
  );
}
