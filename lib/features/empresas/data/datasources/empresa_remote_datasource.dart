import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tourinvest/features/empresas/domain/entities/empresa.dart';

/// Origen de datos remoto de empresas usando Firebase Firestore.
abstract class EmpresaRemoteDatasource {
  Future<List<Empresa>> getEmpresas();
  Future<Empresa> getEmpresa(String id);
  Future<Empresa> crearEmpresa(Empresa empresa);
  Future<Empresa> actualizarEmpresa(Empresa empresa);
  Future<void> eliminarEmpresa(String id, String simbolo);
}

/// Implementación concreta usando Firebase Firestore.
class EmpresaRemoteDatasourceImpl implements EmpresaRemoteDatasource {
  EmpresaRemoteDatasourceImpl();

  @override
  Future<List<Empresa>> getEmpresas() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('empresas')
        .get();
    return snapshot.docs
        .map((doc) => Empresa.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<Empresa> getEmpresa(String id) async {
    final doc = await FirebaseFirestore.instance
        .collection('empresas')
        .doc(id)
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw StateError('No existe la empresa $id');
    }
    return Empresa.fromFirestore(doc.id, data);
  }

  @override
  Future<Empresa> crearEmpresa(Empresa empresa) async {
    final doc = await FirebaseFirestore.instance.collection('empresas').add({
      'nombre': empresa.nombre,
      'simbolo': empresa.simbolo,
      'sector': empresa.sector,
      'pais': empresa.pais,
      'precio': empresa.precio,
      'variacionPorcentual': empresa.variacionPorcentual,
      'creadaEn': FieldValue.serverTimestamp(),
    });
    await _audit(
      'empresa_creada',
      doc.id,
      'Se creó la empresa ${empresa.simbolo}',
    );
    return Empresa(
      id: doc.id,
      nombre: empresa.nombre,
      simbolo: empresa.simbolo,
      sector: empresa.sector,
      pais: empresa.pais,
      precio: empresa.precio,
      variacionPorcentual: empresa.variacionPorcentual,
    );
  }

  @override
  Future<Empresa> actualizarEmpresa(Empresa empresa) async {
    final current = await FirebaseFirestore.instance
        .collection('empresas')
        .doc(empresa.id)
        .get();
    final oldSymbol = current.data()?['simbolo']?.toString();
    if (oldSymbol != null &&
        oldSymbol != empresa.simbolo &&
        await _hasReferences(oldSymbol)) {
      throw StateError(
        'No se puede cambiar el símbolo de una empresa con inversiones o alertas asociadas.',
      );
    }
    await FirebaseFirestore.instance
        .collection('empresas')
        .doc(empresa.id)
        .update({
          'nombre': empresa.nombre,
          'simbolo': empresa.simbolo,
          'sector': empresa.sector,
          'pais': empresa.pais,
          'precio': empresa.precio,
          'variacionPorcentual': empresa.variacionPorcentual,
          'actualizadaEn': FieldValue.serverTimestamp(),
        });
    await _audit(
      'empresa_actualizada',
      empresa.id,
      'Se actualizó la empresa ${empresa.simbolo}',
    );
    return empresa;
  }

  @override
  Future<void> eliminarEmpresa(String id, String simbolo) async {
    if (await _hasReferences(simbolo)) {
      throw StateError(
        'No se puede eliminar una empresa que tenga inversiones o alertas asociadas.',
      );
    }
    final firestore = FirebaseFirestore.instance;
    await firestore.collection('empresas').doc(id).delete();
    final user = FirebaseAuth.instance.currentUser;
    await firestore.collection('auditorias').add({
      'action': 'empresa_eliminada',
      'subjectId': id,
      'description': 'Se eliminó la empresa $simbolo',
      'actorUid': user?.uid,
      'actorEmail': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> _hasReferences(String simbolo) async {
    final firestore = FirebaseFirestore.instance;
    final references = await Future.wait([
      firestore
          .collectionGroup('portafolio')
          .where('simbolo', isEqualTo: simbolo)
          .limit(1)
          .get(),
      firestore
          .collectionGroup('alertas')
          .where('simbolo', isEqualTo: simbolo)
          .limit(1)
          .get(),
    ]);
    return references.any((query) => query.docs.isNotEmpty);
  }

  Future<void> _audit(
    String action,
    String subjectId,
    String description,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('auditorias').add({
      'action': action,
      'subjectId': subjectId,
      'description': description,
      'actorUid': user?.uid,
      'actorEmail': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
