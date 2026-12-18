import 'package:cloud_firestore/cloud_firestore.dart';

class ChapterModel {
  const ChapterModel({required this.title, required this.startSeconds});

  final String title;
  final int startSeconds;

  Duration get start => Duration(seconds: startSeconds);

  factory ChapterModel.fromMap(Map<String, dynamic> map) => ChapterModel(
        title: (map['title'] as String?) ?? '',
        startSeconds: (map['startSeconds'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {'title': title, 'startSeconds': startSeconds};
}

class BookModel {
  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    this.description = '',
    this.coverUrl,
    this.publisher = '',
    this.publicationYear,
    this.category = '',
    this.rating = 0,
    this.ratingCount = 0,
    this.durationSeconds = 0,
    this.audioUrl,
    this.ebookUrl,
    this.chapters = const [],
    this.featured = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final String? coverUrl;
  final String publisher;
  final int? publicationYear;
  final String category;
  final double rating;
  final int ratingCount;
  final int durationSeconds;
  final String? audioUrl;
  final String? ebookUrl;
  final List<ChapterModel> chapters;
  final bool featured;
  final DateTime? createdAt;

  bool get hasAudio => audioUrl != null && audioUrl!.isNotEmpty;
  bool get hasEbook => ebookUrl != null && ebookUrl!.isNotEmpty;
  bool get hasRating => ratingCount > 0 && rating > 0;
  Duration get duration => Duration(seconds: durationSeconds);

  /// « 3h 45m » ou « 28 min ».
  String get durationLabel {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
    return '${m == 0 ? 1 : m} min';
  }

  /// Index du chapitre en cours à cette position (-1 s'il n'y a pas de chapitres).
  int chapterIndexAt(Duration position) {
    if (chapters.isEmpty) return -1;
    for (var i = chapters.length - 1; i >= 0; i--) {
      if (position >= chapters[i].start) return i;
    }
    return 0;
  }

  factory BookModel.fromMap(Map<String, dynamic> map, String id) {
    final rawChapters = (map['chapters'] as List?) ?? const [];
    return BookModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      author: (map['author'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      coverUrl: map['coverUrl'] as String?,
      publisher: (map['publisher'] as String?) ?? '',
      publicationYear: (map['publicationYear'] as num?)?.toInt(),
      category: (map['category'] as String?) ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      audioUrl: map['audioUrl'] as String?,
      ebookUrl: map['ebookUrl'] as String?,
      chapters: rawChapters
          .whereType<Map>()
          .map((e) => ChapterModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      featured: (map['featured'] as bool?) ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'description': description,
        'coverUrl': coverUrl,
        'publisher': publisher,
        'publicationYear': publicationYear,
        'category': category,
        'rating': rating,
        'ratingCount': ratingCount,
        'durationSeconds': durationSeconds,
        'audioUrl': audioUrl,
        'ebookUrl': ebookUrl,
        'chapters': chapters.map((c) => c.toMap()).toList(),
        'featured': featured,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };
}
