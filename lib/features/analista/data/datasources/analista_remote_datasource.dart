import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tourinvest/features/analista/domain/entities/analista_entities.dart';
import 'package:tourinvest/features/analista/domain/entities/reporte_request.dart';
import 'package:tourinvest/features/analista/domain/entities/indicador_liquidez_request.dart';

/// Origen de datos remoto del analista usando Firebase Firestore.
abstract class AnalistaRemoteDatasource {
  Future<List<Reporte>> getReportes();
  Future<IndicadorLiquidez> getIndicador();
  Future<Reporte> crearReporte(ReporteRequest request);
  Future<IndicadorLiquidez> calcularLiquidez(IndicadorLiquidezRequest request);
}

/// Implementación concreta usando Firebase Firestore.
class AnalistaRemoteDatasourceImpl implements AnalistaRemoteDatasource {
  AnalistaRemoteDatasourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  String get _uid =>
      _auth.currentUser?.uid ?? (throw StateError('Sesión requerida.'));
  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('usuarios').doc(_uid).collection('reportes');
  CollectionReference<Map<String, dynamic>> get _indicators => _firestore
      .collection('usuarios')
      .doc(_uid)
      .collection('indicadores_liquidez');

  @override
  Future<List<Reporte>> getReportes() async {
    final snapshot = await _reports
        .orderBy('fechaGeneracion', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Reporte.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<IndicadorLiquidez> getIndicador() async {
    final snapshot = await _indicators
        .orderBy('calculadoEn', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return const IndicadorLiquidez(valor: 0);
    return IndicadorLiquidez.fromFirestore(
      snapshot.docs.first.id,
      snapshot.docs.first.data(),
    );
  }

  @override
  Future<Reporte> crearReporte(ReporteRequest request) async {
    final profile = await _firestore.collection('usuarios').doc(_uid).get();
    final profileData = profile.data() ?? const <String, dynamic>{};
    final autor =
        '${profileData['nombre1'] ?? ''} ${profileData['apellido1'] ?? ''}'
            .trim();
    final companySnapshot = await _firestore
        .collection('empresas')
        .doc(request.idEmpresa)
        .get();
    final companyName =
        companySnapshot.data()?['nombre'] as String? ??
        'Empresa ${request.idEmpresa}';
    final docRef = await _reports.add({
      ...request.toFirestore(),
      'autor': autor.isEmpty ? (_auth.currentUser?.email ?? '') : autor,
      'nombreEmpresa': companyName,
      'fechaGeneracion': FieldValue.serverTimestamp(),
    });
    return Reporte(
      id: docRef.id,
      titulo: request.titulo,
      descripcion: request.descripcion,
      nombreEmpresa: companyName,
      autor: autor,
      fechaGeneracion: DateTime.now(),
    );
  }

  @override
  Future<IndicadorLiquidez> calcularLiquidez(
    IndicadorLiquidezRequest request,
  ) async {
    final valor = request.pasivoCorriente > 0
        ? request.activoCorriente / request.pasivoCorriente
        : 0.0;
    await _indicators.add({
      ...request.toFirestore(),
      'valor': valor,
      'calculadoEn': FieldValue.serverTimestamp(),
    });
    return IndicadorLiquidez(valor: valor);
  }
}
