import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';

/// Données de DÉMONSTRATION (développement uniquement).
/// Audio : morceaux de test SoundHelix (placeholders, pas de contenu réel).
/// Couvertures : images aléatoires picsum.photos (placeholders).
/// Les notes sont à 0 volontairement : aucune fausse note n'est créée.
class DevSeedService {
  DevSeedService(this._db);
  final FirebaseFirestore _db;

  static const _audio = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-';

  List<BookModel> _demoBooks() {
    ChapterModel c(String t, int s) => ChapterModel(title: t, startSeconds: s);
    return [
      BookModel(
        id: 'demo-pensees',
        title: 'Pensées pour moi-même',
        author: 'Marc Aurèle',
        publisher: 'Éd. Annonce Étudiant',
        description: 'Contenu de démonstration (audio de test).',
        coverUrl: 'https://picsum.photos/seed/pensees/400/600',
        category: 'Philosophie',
        durationSeconds: 300,
        audioUrl: '${_audio}1.mp3',
        chapters: [
          c('Chapitre 1 : Les leçons reçues', 0),
          c('Chapitre 2 : Le devoir du jour', 90),
          c('Chapitre 3 : De la sérénité', 180),
        ],
      ),
      BookModel(
        id: 'demo-ethique',
        title: "L'Éthique à Nicomaque",
        author: 'Aristote',
        publisher: 'Traduction : Tricot',
        description: 'Contenu de démonstration (audio de test).',
        coverUrl: 'https://picsum.photos/seed/ethique/400/600',
        category: 'Philosophie',
        durationSeconds: 300,
        audioUrl: '${_audio}2.mp3',
        featured: true,
        chapters: [
          c('Livre I : Le bonheur', 0),
          c('Livre II : La vertu morale', 100),
          c('Livre III : Le choix', 200),
        ],
      ),
      BookModel(
        id: 'demo-methode',
        title: 'Discours de la méthode',
        author: 'René Descartes',
        publisher: 'Éd. Annonce Étudiant',
        description: 'Contenu de démonstration (audio de test).',
        coverUrl: 'https://picsum.photos/seed/methode/400/600',
        category: 'Philosophie',
        durationSeconds: 300,
        audioUrl: '${_audio}3.mp3',
        chapters: [
          c('Première partie', 0),
          c('Deuxième partie', 100),
          c('Troisième partie', 200),
        ],
      ),
      BookModel(
        id: 'demo-candide',
        title: 'Candide',
        author: 'Voltaire',
        publisher: 'Éd. Annonce Étudiant',
        description: 'Contenu de démonstration (audio de test).',
        coverUrl: 'https://picsum.photos/seed/candide/400/600',
        category: 'Littérature',
        durationSeconds: 300,
        audioUrl: '${_audio}4.mp3',
        chapters: [
          c('Chapitres 1 à 5', 0),
          c('Chapitres 6 à 10', 100),
          c('Chapitres 11 à 15', 200),
        ],
      ),
    ];
  }

  Future<void> seedBooks() async {
    final batch = _db.batch();
    for (final book in _demoBooks()) {
      batch.set(_db.collection('books').doc(book.id), book.toMap());
    }
    await batch.commit();
  }
}
