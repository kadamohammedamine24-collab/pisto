import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // LOGIN
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e, st) {
      debugPrint('FIREBASE LOGIN CODE: ${e.code}');
      debugPrint('FIREBASE LOGIN MESSAGE: ${e.message}');
      debugPrintStack(stackTrace: st);

      throw AppException(_message(e.code));
    } catch (e, st) {
      debugPrint('LOGIN UNKNOWN ERROR: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }

  // REGISTER
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = cred.user!;

      await user.updateDisplayName(name.trim());

      await _db.collection('users').doc(user.uid).set(
        UserModel.newUserMap(
          uid: user.uid,
          name: name.trim(),
          email: email.trim(),
        ),
      );
    } on FirebaseAuthException catch (e, st) {
      debugPrint('FIREBASE REGISTER CODE: ${e.code}');
      debugPrint('FIREBASE REGISTER MESSAGE: ${e.message}');
      debugPrintStack(stackTrace: st);

      throw AppException(_message(e.code));
    } catch (e, st) {
      debugPrint('REGISTER UNKNOWN ERROR: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }

  // PASSWORD RESET
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );
    } on FirebaseAuthException catch (e, st) {
      debugPrint('FIREBASE RESET CODE: ${e.code}');
      debugPrint('FIREBASE RESET MESSAGE: ${e.message}');
      debugPrintStack(stackTrace: st);

      throw AppException(_message(e.code));
    } catch (e, st) {
      debugPrint('RESET UNKNOWN ERROR: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }

  // LOGOUT
  Future<void> signOut() => _auth.signOut();

  // ERROR MESSAGES
  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Adresse e-mail invalide.';

      case 'user-disabled':
        return 'Ce compte a été désactivé.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou mot de passe incorrect.';

      case 'email-already-in-use':
        return 'Un compte existe déjà avec cette adresse e-mail.';

      case 'weak-password':
        return 'Mot de passe trop faible (8 caractères minimum).';

      case 'network-request-failed':
        return 'Connexion impossible. Vérifiez votre accès à Internet.';

      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez dans quelques minutes.';

      case 'operation-not-allowed':
        return 'La connexion par e-mail et mot de passe n’est pas activée dans Firebase.';

      case 'unauthorized-domain':
        return 'Ce domaine n’est pas autorisé dans Firebase Authentication.';

      case 'invalid-api-key':
        return 'La clé API Firebase est invalide.';

      default:
        return 'Une erreur est survenue. Veuillez réessayer.';
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  ),
);
