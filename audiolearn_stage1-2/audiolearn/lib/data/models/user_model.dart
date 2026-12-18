import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.createdAt,
    this.preferredLanguage = 'fr',
    this.dailyStudyGoalMinutes = 30,
    this.favoriteBookIds = const [],
    this.followedPodcastIds = const [],
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime? createdAt;
  final String preferredLanguage;
  final int dailyStudyGoalMinutes;
  final List<String> favoriteBookIds;
  final List<String> followedPodcastIds;

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) => UserModel(
        uid: uid,
        name: (map['name'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        photoUrl: map['photoUrl'] as String?,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
        preferredLanguage: (map['preferredLanguage'] as String?) ?? 'fr',
        dailyStudyGoalMinutes: (map['dailyStudyGoalMinutes'] as num?)?.toInt() ?? 30,
        favoriteBookIds: List<String>.from((map['favoriteBookIds'] as List?) ?? const []),
        followedPodcastIds:
            List<String>.from((map['followedPodcastIds'] as List?) ?? const []),
      );

  /// Document créé à l'inscription (aucun mot de passe n'est jamais stocké).
  static Map<String, dynamic> newUserMap({
    required String uid,
    required String name,
    required String email,
  }) =>
      {
        'uid': uid,
        'name': name,
        'email': email,
        'photoUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
        'preferredLanguage': 'fr',
        'dailyStudyGoalMinutes': 30,
        'favoriteBookIds': <String>[],
        'followedPodcastIds': <String>[],
      };
}
