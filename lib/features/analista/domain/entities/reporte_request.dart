/// DTO para crear un reporte del analista.
class ReporteRequest {
  const ReporteRequest({
    required this.idEmpresa,
    required this.titulo,
    required this.descripcion,
  });

  final String idEmpresa;
  final String titulo;
  final String descripcion;

  Map<String, dynamic> toFirestore() => {
    'idEmpresa': idEmpresa,
    'titulo': titulo,
    'descripcion': descripcion,
  };
}
