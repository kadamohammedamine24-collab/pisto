import 'package:flutter/foundation.dart';

import '../../../data/models/book_model.dart';

enum SleepTimerOption {
  off('Désactivé', 'Minuteur'),
  min5('5 minutes', 'Minuteur : 5m', minutes: 5),
  min10('10 minutes', 'Minuteur : 10m', minutes: 10),
  min15('15 minutes', 'Minuteur : 15m', minutes: 15),
  min30('30 minutes', 'Minuteur : 30m', minutes: 30),
  min45('45 minutes', 'Minuteur : 45m', minutes: 45),
  min60('60 minutes', 'Minuteur : 60m', minutes: 60),
  endOfChapter('Fin du chapitre', 'Minuteur : fin chap.');

  const SleepTimerOption(this.label, this.buttonLabel, {this.minutes});
  final String label;
  final String buttonLabel;
  final int? minutes;
}

@immutable
class AudioState {
  const AudioState({
    this.book,
    this.playing = false,
    this.loading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.sleep = SleepTimerOption.off,
    this.error,
  });

  final BookModel? book;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration duration;
  final double speed;
  final SleepTimerOption sleep;
  final String? error;

  AudioState copyWith({
    BookModel? book,
    bool clearBook = false,
    bool? playing,
    bool? loading,
    Duration? position,
    Duration? duration,
    double? speed,
    SleepTimerOption? sleep,
    String? error,
    bool clearError = false,
  }) {
    return AudioState(
      book: clearBook ? null : (book ?? this.book),
      playing: playing ?? this.playing,
      loading: loading ?? this.loading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      sleep: sleep ?? this.sleep,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
