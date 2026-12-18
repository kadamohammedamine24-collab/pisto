import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book_model.dart';
import '../services/firebase_service.dart';

class BookRepository {
  BookRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('books');

  Stream<List<BookModel>> watchBooks({int limit = 50}) => _col
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map((d) => BookModel.fromMap(d.data(), d.id)).toList());

  Future<BookModel?> getBook(String id) async {
    final doc = await _col.doc(id).get();
    final data = doc.data();
    return data == null ? null : BookModel.fromMap(data, doc.id);
  }
}

final bookRepositoryProvider =
    Provider<BookRepository>((ref) => BookRepository(ref.watch(firestoreProvider)));
