import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/features/administrador/domain/entities/usuario.dart';
import 'package:tourinvest/firebase_options.dart';

abstract class AdminUsuarioRemoteDatasource {
  Future<List<AppUser>> getUsuarios();
  Future<AppUser> suspenderUsuario(String id);
  Future<AppUser> activarUsuario(String id);
  Future<AppUser> crearUsuario(AppUser user, String password);
  Future<AppUser> actualizarUsuario(String id, AppUser user);
  Future<void> eliminarUsuario(String id);
}

/// Operaciones administrativas requieren un custom claim admin en Firebase Auth.
class AdminUsuarioRemoteDatasourceImpl implements AdminUsuarioRemoteDatasource {
  AdminUsuarioRemoteDatasourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('usuarios');

  @override
  Future<List<AppUser>> getUsuarios() async {
    final snapshot = await _users.orderBy('nombre1').get();
    return snapshot.docs
        .map((doc) => AppUser.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<AppUser> suspenderUsuario(String id) async {
    await _users.doc(id).update({
      'estado': 'suspendido',
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('roles').doc(id).set({
      'estado': 'suspendido',
    }, SetOptions(merge: true));
    await _audit('usuario_suspendido', id, 'Se suspendió el acceso al perfil');
    final doc = await _users.doc(id).get();
    return AppUser.fromFirestore(doc.id, doc.data() ?? const {});
  }

  @override
  Future<AppUser> activarUsuario(String id) async {
    await _users.doc(id).update({
      'estado': 'activo',
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('roles').doc(id).set({
      'estado': 'activo',
    }, SetOptions(merge: true));
    await _audit('usuario_activado', id, 'Se reactivó el acceso al perfil');
    final doc = await _users.doc(id).get();
    return AppUser.fromFirestore(doc.id, doc.data() ?? const {});
  }

  @override
  Future<AppUser> crearUsuario(AppUser user, String password) async {
    // La app secundaria crea la cuenta sin cerrar la sesión del administrador.
    final existingApps = Firebase.apps
        .where((app) => app.name == 'tourinvest-user-provisioning')
        .toList();
    final secondaryApp = existingApps.isNotEmpty
        ? existingApps.first
        : await Firebase.initializeApp(
            name: 'tourinvest-user-provisioning',
            options: DefaultFirebaseOptions.currentPlatform,
          );
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
    String? createdUid;
    try {
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: user.correo.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      createdUid = uid;
      await credential.user!.updateDisplayName(user.nombre);
      await _users.doc(uid).set({
        'nombre1': user.nombre,
        'apellido1': user.apellido,
        'cedula': user.cedula,
        'fechaNacimiento': user.fechaNacimiento,
        'correo': user.correo.trim().toLowerCase(),
        'rol': user.rol,
        'estado': 'activo',
        'creadoEn': FieldValue.serverTimestamp(),
      });
      await _firestore.collection('roles').doc(uid).set({
        'nombre1': user.nombre,
        'correo': user.correo.trim().toLowerCase(),
        'rol': user.rol,
        'estado': 'activo',
      });
      await _audit('usuario_creado', uid, 'Se creó ${user.rol} ${user.correo}');
      return AppUser(
        id: uid,
        nombre: user.nombre,
        correo: user.correo,
        rol: user.rol,
        estado: 'Activo',
      );
    } catch (_) {
      if (createdUid != null) {
        try {
          await _users.doc(createdUid).delete();
        } catch (_) {}
      }
      final createdUser = secondaryAuth.currentUser;
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }
      try {
        await secondaryAuth.signOut();
      } catch (_) {}
      rethrow;
    } finally {
      try {
        await secondaryAuth.signOut();
      } catch (_) {}
      if (existingApps.isEmpty) await secondaryApp.delete();
    }
  }

  @override
  Future<AppUser> actualizarUsuario(String id, AppUser user) async {
    await _users.doc(id).update({
      'nombre1': user.nombre,
      'apellido1': user.apellido,
      'correo': user.correo.trim().toLowerCase(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('roles').doc(id).set({
      'nombre1': user.nombre,
      'correo': user.correo.trim().toLowerCase(),
    }, SetOptions(merge: true));
    await _audit(
      'usuario_actualizado',
      id,
      'Se actualizaron los datos del perfil',
    );
    return user;
  }

  @override
  Future<void> eliminarUsuario(String id) async {
    // Borrar el documento no elimina el usuario de Firebase Authentication.
    // Se fuerza el flujo reversible de suspensión hasta contar con una función
    // administrativa que elimine ambas entidades de forma atómica.
    throw UnsupportedError(
      'Suspende la cuenta para conservar la trazabilidad y evitar accesos huérfanos.',
    );
  }

  Future<void> _audit(
    String action,
    String subjectId,
    String description,
  ) async {
    await _firestore.collection('auditorias').add({
      'action': action,
      'subjectId': subjectId,
      'description': description,
      'actorUid': FirebaseAuth.instance.currentUser?.uid,
      'actorEmail': FirebaseAuth.instance.currentUser?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
