import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_progress_model.dart';
import '../services/firebase_service.dart';

class ProgressRepository {
  ProgressRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('userProgress');

  /// Dernière écoute de l'utilisateur.
  /// Nécessite un index composite (uid ASC, lastListenedAt DESC) :
  /// Firestore affiche le lien de création dans la console au premier appel.
  Stream<UserProgressModel?> watchLatest(String uid) => _col
      .where('uid', isEqualTo: uid)
      .orderBy('lastListenedAt', descending: true)
      .limit(1)
      .snapshots()
      .map((s) => s.docs.isEmpty ? null : UserProgressModel.fromMap(s.docs.first.data()));

  Future<void> save({
    required String uid,
    required String contentId,
    required String contentType,
    required int positionSeconds,
    required int durationSeconds,
    bool completed = false,
  }) {
    return _col.doc('${uid}_$contentId').set({
      'uid': uid,
      'contentId': contentId,
      'contentType': contentType,
      'currentPositionSeconds': positionSeconds,
      'durationSeconds': durationSeconds,
      'completed': completed,
      'lastListenedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

final progressRepositoryProvider =
    Provider<ProgressRepository>((ref) => ProgressRepository(ref.watch(firestoreProvider)));
