import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tourinvest/core/constants/user_roles.dart';
import 'package:tourinvest/features/authentication/domain/entities/user.dart'
    as app_user;

/// Origen de datos remoto de autenticación usando Firebase Auth.
abstract class AuthRemoteDatasource {
  app_user.User? get currentUser;
  Future<app_user.User?> loadCurrentUser();
  Stream<app_user.User?> get authStateChanges;
  Future<String> signInWithEmailAndPassword(String email, String password);
  Future<String> registerWithEmailAndPassword(
    String email,
    String password,
    String nombre1,
    String apellido1,
    String cedula,
    String fechaNacimiento,
  );
  Future<String> recoverPassword(String email);
  Future<void> signOut();
  Future<app_user.User?> signInWithGoogle();
}

/// Implementación concreta usando Firebase Auth.
class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  static Future<void>? _googleSignInInitialization;

  AuthRemoteDatasourceImpl({
    firebase.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? firebase.FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final firebase.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  app_user.User? _mapUser(
    firebase.User? user, [
    Map<String, dynamic>? profile,
    bool canVerifyRoles = false,
  ]) {
    if (user == null) return null;
    final data = profile ?? const <String, dynamic>{};
    return app_user.User(
      id: user.uid,
      nombre1: (data['nombre1'] as String?) ?? user.displayName ?? '',
      correo: user.email ?? '',
      rol: UserRole.normalize(data['rol'] as String?) ?? UserRole.investor,
      token: user.uid,
      canVerifyRoles: canVerifyRoles,
    );
  }

  Future<app_user.User?> _mapAuthenticatedUser(
    firebase.User? user,
    Map<String, dynamic>? profile,
  ) async {
    if (user == null) return null;
    final token = await user.getIdTokenResult();
    return _mapUser(
      user,
      profile,
      token.claims?['roleVerifier'] == true || token.claims?['admin'] == true,
    );
  }

  @override
  app_user.User? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<app_user.User?> loadCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final profile = await _firestore.collection('usuarios').doc(user.uid).get();
    final data = profile.data();
    if ((data?['estado'] as String?)?.toLowerCase() == 'suspendido') {
      await _auth.signOut();
      throw StateError('La cuenta está suspendida. Contacta al administrador.');
    }
    return _mapAuthenticatedUser(user, data);
  }

  @override
  Stream<app_user.User?> get authStateChanges =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user == null) return null;
        final doc = await _firestore.collection('usuarios').doc(user.uid).get();
        return _mapAuthenticatedUser(user, doc.data());
      });

  @override
  Future<String> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!.uid;
  }

  @override
  Future<String> registerWithEmailAndPassword(
    String email,
    String password,
    String nombre1,
    String apellido1,
    String cedula,
    String fechaNacimiento,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(nombre1.trim());
    await _firestore.collection('usuarios').doc(user.uid).set({
      'nombre1': nombre1.trim(),
      'apellido1': apellido1.trim(),
      'cedula': cedula.trim(),
      'fechaNacimiento': fechaNacimiento,
      'correo': user.email,
      'rol': UserRole.investor,
      'estado': 'activo',
      'creadoEn': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('roles').doc(user.uid).set({
      'nombre1': nombre1.trim(),
      'correo': user.email,
      'rol': UserRole.investor,
      'estado': 'activo',
    });
    return user.uid;
  }

  @override
  Future<String> recoverPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
    return 'Se ha enviado un enlace para restablecer la contraseña a $email';
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<app_user.User?> signInWithGoogle() async {
    if (kIsWeb) {
      final result = await _auth.signInWithPopup(firebase.GoogleAuthProvider());
      return _ensureProfile(result.user);
    }

    final googleSignIn = GoogleSignIn.instance;
    await (_googleSignInInitialization ??= googleSignIn.initialize());
    final googleUser = await googleSignIn.authenticate();
    final credential = firebase.GoogleAuthProvider.credential(
      idToken: googleUser.authentication.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    return _ensureProfile(result.user);
  }

  Future<app_user.User?> _ensureProfile(firebase.User? user) async {
    if (user == null) return null;
    final ref = _firestore.collection('usuarios').doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'nombre1': user.displayName ?? '',
        'correo': user.email,
        'rol': UserRole.investor,
        'estado': 'activo',
        'creadoEn': FieldValue.serverTimestamp(),
      });
      await _firestore.collection('roles').doc(user.uid).set({
        'nombre1': user.displayName ?? '',
        'correo': user.email,
        'rol': UserRole.investor,
        'estado': 'activo',
      });
    }
    return _mapAuthenticatedUser(user, doc.data());
  }
}
