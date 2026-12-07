/// DTO para calcular el indicador de liquidez corriente.
class IndicadorLiquidezRequest {
  const IndicadorLiquidezRequest({
    required this.activoCorriente,
    required this.pasivoCorriente,
  });

  final double activoCorriente;
  final double pasivoCorriente;

  Map<String, dynamic> toFirestore() => {
    'activoCorriente': activoCorriente,
    'pasivoCorriente': pasivoCorriente,
  };
}
