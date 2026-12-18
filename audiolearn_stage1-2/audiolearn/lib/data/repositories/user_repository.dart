import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/firebase_service.dart';

class UserRepository {
  UserRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  Stream<UserModel?> watchUser(String uid) => _doc(uid).snapshots().map((s) {
        final data = s.data();
        return data == null ? null : UserModel.fromMap(data, s.id);
      });

  Future<void> setFavorite(String uid, String bookId, bool favorite) {
    return _doc(uid).set({
      'favoriteBookIds':
          favorite ? FieldValue.arrayUnion([bookId]) : FieldValue.arrayRemove([bookId]),
    }, SetOptions(merge: true));
  }
}

final userRepositoryProvider =
    Provider<UserRepository>((ref) => UserRepository(ref.watch(firestoreProvider)));
