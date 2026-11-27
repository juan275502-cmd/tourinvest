import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';
import 'package:tourinvest/features/inversionista/data/models/inversionista_models.dart';
import 'package:tourinvest/features/inversionista/domain/entities/inversionista_entities.dart';

abstract class InversionistaRemoteDatasource {
  Future<PortfolioSummary> getResumen();
  Future<List<Position>> getPortafolio();
  Future<Position> invertir(Empresa empresa, int cantidad);
  Future<List<AlertResumen>> getAlertas();
  Future<String> crearAlerta(AlertaRequest request);
  Future<String> cancelarAlerta(String id);
}

/// Toda escritura y lectura financiera queda aislada bajo el UID autenticado.
class InversionistaRemoteDatasourceImpl
    implements InversionistaRemoteDatasource {
  InversionistaRemoteDatasourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Debes iniciar sesión para consultar tu portafolio.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _portfolio =>
      _firestore.collection('usuarios').doc(_uid).collection('portafolio');
  CollectionReference<Map<String, dynamic>> get _alerts =>
      _firestore.collection('usuarios').doc(_uid).collection('alertas');

  @override
  Future<PortfolioSummary> getResumen() async {
    final results = await Future.wait([
      _portfolio.get(),
      _alerts.where('activa', isEqualTo: true).get(),
      _firestore.collection('usuarios').doc(_uid).get(),
    ]);
    final positions = (results[0] as QuerySnapshot<Map<String, dynamic>>).docs
        .map((doc) => Position.fromFirestore(doc.id, doc.data()))
        .toList();
    final activeAlerts = (results[1] as QuerySnapshot<Map<String, dynamic>>)
        .docs
        .map((doc) => Alert.fromFirestore(doc.id, doc.data()))
        .toList();
    final profile =
        (results[2] as DocumentSnapshot<Map<String, dynamic>>).data() ??
        const {};
    final invested = positions.fold<double>(
      0,
      (total, position) => total + position.cantidad * position.precioCompra,
    );
    final current = positions.fold<double>(
      0,
      (total, position) => total + position.valorActual,
    );
    return PortfolioSummary(
      nombreUsuario:
          (profile['nombre1'] as String?) ??
          _auth.currentUser?.displayName ??
          'Inversionista',
      valorTotal: current,
      totalInvertido: invested,
      rendimientoTotalPorcentual: invested == 0
          ? 0
          : (current - invested) / invested * 100,
      posiciones: positions,
      alertasActivas: activeAlerts,
    );
  }

  @override
  Future<List<Position>> getPortafolio() async {
    final snapshot = await _portfolio.get();
    return snapshot.docs
        .map((doc) => Position.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<Position> invertir(Empresa empresa, int cantidad) async {
    if (cantidad <= 0) {
      throw ArgumentError('La cantidad debe ser mayor que cero.');
    }
    final reference = _portfolio.doc(empresa.id);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final previous = snapshot.data();
      final previousQuantity = (previous?['cantidad'] as num? ?? 0).toInt();
      final previousPrice =
          (previous?['precioCompra'] as num? ?? empresa.precio).toDouble();
      final totalQuantity = previousQuantity + cantidad;
      final weightedPrice =
          ((previousQuantity * previousPrice) + (cantidad * empresa.precio)) /
          totalQuantity;
      final value = Position(
        nombreEmpresa: empresa.nombre,
        simbolo: empresa.simbolo,
        cantidad: totalQuantity,
        precioCompra: weightedPrice,
        precioActual: empresa.precio,
        valorActual: totalQuantity * empresa.precio,
      );
      transaction.set(reference, value.toFirestore());
      return value;
    });
  }

  @override
  Future<List<AlertResumen>> getAlertas() async {
    final snapshot = await _alerts.get();
    return snapshot.docs
        .map((doc) => AlertResumen.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<String> crearAlerta(AlertaRequest request) async {
    final doc = await _alerts.add(request.toFirestore());
    await doc.update({'creadaEn': FieldValue.serverTimestamp()});
    return doc.id;
  }

  @override
  Future<String> cancelarAlerta(String id) async {
    await _alerts.doc(id).update({
      'activa': false,
      'tipo': 'Cancelada',
      'actualizadaEn': FieldValue.serverTimestamp(),
    });
    return 'Alerta cancelada';
  }
}
