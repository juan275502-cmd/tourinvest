/// Entidad de dominio: resumen del portafolio del inversionista (contrato del backend /resumen).
class PortfolioSummary {
  const PortfolioSummary({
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
  final List<Position> posiciones;
  final List<Alert> alertasActivas;

  /// Convierte un documento de Firestore a entidad PortfolioSummary.
  factory PortfolioSummary.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) => PortfolioSummary(
    nombreUsuario: data['nombreUsuario'] as String? ?? '',
    valorTotal: (data['valorTotal'] as num? ?? 0).toDouble(),
    totalInvertido: (data['totalInvertido'] as num? ?? 0).toDouble(),
    rendimientoTotalPorcentual:
        (data['rendimientoTotalPorcentual'] as num? ?? 0).toDouble(),
    posiciones:
        (data['posiciones'] as List<dynamic>?)
            ?.map((e) => Position.fromFirestore('', e as Map<String, dynamic>))
            .toList() ??
        [],
    alertasActivas:
        (data['alertasActivas'] as List<dynamic>?)
            ?.map((e) => Alert.fromFirestore('', e as Map<String, dynamic>))
            .toList() ??
        [],
  );

  /// Convierte la entidad PortfolioSummary a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'nombreUsuario': nombreUsuario,
    'valorTotal': valorTotal,
    'totalInvertido': totalInvertido,
    'rendimientoTotalPorcentual': rendimientoTotalPorcentual,
    'posiciones': posiciones.map((e) => e.toFirestore()).toList(),
    'alertasActivas': alertasActivas.map((e) => e.toFirestore()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PortfolioSummary &&
          runtimeType == other.runtimeType &&
          nombreUsuario == other.nombreUsuario &&
          valorTotal == other.valorTotal;

  @override
  int get hashCode =>
      nombreUsuario.hashCode ^
      valorTotal.hashCode ^
      rendimientoTotalPorcentual.hashCode;
}

/// Entidad de dominio: una posición de portafolio (una empresa invertida).
class Position {
  const Position({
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

  double get rendimientoTotal => (valorActual - (cantidad * precioCompra));

  double get rendimientoPorcentualCalc => cantidad > 0 && precioCompra > 0
      ? ((valorActual - (cantidad * precioCompra)) /
                (cantidad * precioCompra)) *
            100
      : 0.0;

  /// Convierte un documento de Firestore a entidad Position.
  factory Position.fromFirestore(String id, Map<String, dynamic> data) =>
      Position(
        nombreEmpresa: data['nombreEmpresa'] as String? ?? '',
        simbolo: data['simbolo'] as String? ?? '',
        cantidad: (data['cantidad'] as num? ?? 0).toInt(),
        precioCompra: (data['precioCompra'] as num? ?? 0).toDouble(),
        precioActual: (data['precioActual'] as num? ?? 0).toDouble(),
        valorActual: (data['valorActual'] as num? ?? 0).toDouble(),
        rendimientoPorcentual: (data['rendimientoPorcentual'] as num?)
            ?.toDouble(),
      );

  /// Convierte la entidad Position a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'nombreEmpresa': nombreEmpresa,
    'simbolo': simbolo,
    'cantidad': cantidad,
    'precioCompra': precioCompra,
    'precioActual': precioActual,
    'valorActual': valorActual,
    'rendimientoPorcentual': rendimientoPorcentual,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position &&
          runtimeType == other.runtimeType &&
          simbolo == other.simbolo;

  @override
  int get hashCode => simbolo.hashCode;
}

/// Entidad de dominio: una alerta de precio del inversionista.
class Alert {
  const Alert({
    required this.id,
    required this.empresa,
    required this.simbolo,
    required this.tipo,
    required this.precioObjetivo,
    required this.activa,
  });

  final String id;
  final String empresa;
  final String simbolo;
  final String tipo; // 'Activa' | 'Cancelada'
  final double precioObjetivo;
  final bool activa;

  /// Convierte un documento de Firestore a entidad Alert.
  factory Alert.fromFirestore(String id, Map<String, dynamic> data) => Alert(
    id: id.isNotEmpty ? id : data['id'] ?? '',
    empresa: data['empresa'] as String? ?? '',
    simbolo: data['simbolo'] as String? ?? '',
    tipo:
        data['tipo'] as String? ??
        ((data['activa'] as bool? ?? true) ? 'Activa' : 'Cancelada'),
    precioObjetivo: (data['precioObjetivo'] as num? ?? 0).toDouble(),
    activa: data['activa'] as bool? ?? true,
  );

  /// Convierte la entidad Alert a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'empresa': empresa,
    'simbolo': simbolo,
    'tipo': tipo,
    'precioObjetivo': precioObjetivo,
    'activa': activa,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Alert && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Entidad de dominio: resumen de una alerta (para la colección de alertas resumidas).
class AlertResumen {
  const AlertResumen({
    required this.id,
    required this.empresa,
    required this.simbolo,
    required this.tipo,
    required this.precioObjetivo,
    required this.activa,
  });

  final String id;
  final String empresa;
  final String simbolo;
  final String tipo; // 'Activa' | 'Cancelada'
  final double precioObjetivo;
  final bool activa;

  /// Convierte un documento de Firestore a entidad AlertResumen.
  factory AlertResumen.fromFirestore(String id, Map<String, dynamic> data) =>
      AlertResumen(
        id: id.isNotEmpty ? id : data['id'] ?? '',
        empresa: data['empresa'] as String? ?? '',
        simbolo: data['simbolo'] as String? ?? '',
        tipo:
            data['tipo'] as String? ??
            ((data['activa'] as bool? ?? true) ? 'Activa' : 'Cancelada'),
        precioObjetivo: (data['precioObjetivo'] as num? ?? 0).toDouble(),
        activa: data['activa'] as bool? ?? true,
      );

  /// Convierte la entidad AlertResumen a un mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'empresa': empresa,
    'simbolo': simbolo,
    'tipo': tipo,
    'precioObjetivo': precioObjetivo,
    'activa': activa,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AlertResumen && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
