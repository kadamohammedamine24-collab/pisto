import 'package:cloud_firestore/cloud_firestore.dart';

class UserProgressModel {
  const UserProgressModel({
    required this.uid,
    required this.contentId,
    required this.contentType,
    required this.currentPositionSeconds,
    required this.durationSeconds,
    this.completed = false,
    this.lastListenedAt,
  });

  final String uid;
  final String contentId;
  final String contentType;
  final int currentPositionSeconds;
  final int durationSeconds;
  final bool completed;
  final DateTime? lastListenedAt;

  Duration get position => Duration(seconds: currentPositionSeconds);
  double get fraction =>
      durationSeconds <= 0 ? 0 : (currentPositionSeconds / durationSeconds).clamp(0.0, 1.0);

  factory UserProgressModel.fromMap(Map<String, dynamic> map) => UserProgressModel(
        uid: (map['uid'] as String?) ?? '',
        contentId: (map['contentId'] as String?) ?? '',
        contentType: (map['contentType'] as String?) ?? 'audiobook',
        currentPositionSeconds: (map['currentPositionSeconds'] as num?)?.toInt() ?? 0,
        durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
        completed: (map['completed'] as bool?) ?? false,
        lastListenedAt: (map['lastListenedAt'] as Timestamp?)?.toDate(),
      );
}
