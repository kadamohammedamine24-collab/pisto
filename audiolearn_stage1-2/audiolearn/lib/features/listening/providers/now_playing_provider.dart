import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/book_model.dart';
import '../../../data/models/user_progress_model.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../library/providers/book_providers.dart';
import 'audio_controller.dart';

class NowPlayingData {
  const NowPlayingData({
    required this.book,
    required this.position,
    required this.duration,
    required this.speed,
    required this.isPlaying,
    required this.isLoading,
    required this.isLive,
  });

  final BookModel book;
  final Duration position;
  final Duration duration;
  final double speed;
  final bool isPlaying;
  final bool isLoading;

  /// true : le livre est chargé dans le lecteur ; false : simple reprise sauvegardée.
  final bool isLive;

  double get fraction => duration.inMilliseconds <= 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  Duration get remaining {
    final r = duration - position;
    return r.isNegative ? Duration.zero : r;
  }
}

final latestProgressProvider = StreamProvider<UserProgressModel?>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(progressRepositoryProvider).watchLatest(uid);
});

/// Livre en cours : lecteur actif en priorité, sinon dernière écoute sauvegardée.
final nowPlayingProvider = Provider<AsyncValue<NowPlayingData?>>((ref) {
  final audio = ref.watch(audioControllerProvider);
  final live = audio.book;
  if (live != null) {
    return AsyncData(NowPlayingData(
      book: live,
      position: audio.position,
      duration: audio.duration > Duration.zero ? audio.duration : live.duration,
      speed: audio.speed,
      isPlaying: audio.playing,
      isLoading: audio.loading,
      isLive: true,
    ));
  }

  final progress = ref.watch(latestProgressProvider);
  final books = ref.watch(booksProvider);
  if (progress.isLoading || books.isLoading) return const AsyncLoading();
  if (progress.hasError) return AsyncError(progress.error!, progress.stackTrace ?? StackTrace.current);

  final p = progress.valueOrNull;
  if (p == null) return const AsyncData(null);

  BookModel? book;
  for (final b in books.valueOrNull ?? const <BookModel>[]) {
    if (b.id == p.contentId) {
      book = b;
      break;
    }
  }
  if (book == null || !book.hasAudio) return const AsyncData(null);

  final duration = p.durationSeconds > 0 ? Duration(seconds: p.durationSeconds) : book.duration;
  return AsyncData(NowPlayingData(
    book: book,
    position: p.position,
    duration: duration,
    speed: audio.speed,
    isPlaying: false,
    isLoading: false,
    isLive: false,
  ));
});
