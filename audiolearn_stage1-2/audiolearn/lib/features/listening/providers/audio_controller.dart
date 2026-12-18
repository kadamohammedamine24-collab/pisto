import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/book_model.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/services/audio_player_service.dart';
import 'audio_state.dart';

class AudioController extends StateNotifier<AudioState> {
  AudioController({
    required AudioPlayerService service,
    required ProgressRepository progressRepository,
    required String? Function() uidReader,
  })  : _service = service,
        _progress = progressRepository,
        _uid = uidReader,
        super(const AudioState()) {
    _listen();
  }

  final AudioPlayerService _service;
  final ProgressRepository _progress;
  final String? Function() _uid;

  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _sleepTimer;
  Duration? _sleepEndPosition;
  DateTime _lastSave = DateTime.fromMillisecondsSinceEpoch(0);

  static const _errorMessage =
      'Impossible de lire ce contenu audio. Vérifiez votre connexion et réessayez.';

  void _listen() {
    _subs.add(_service.playerStateStream.listen((ps) {
      final loading = ps.processingState == ProcessingState.loading ||
          ps.processingState == ProcessingState.buffering;
      state = state.copyWith(playing: ps.playing, loading: loading);
      if (ps.processingState == ProcessingState.completed) {
        _onCompleted();
      } else if (!ps.playing) {
        _saveProgress();
      }
    }));
    _subs.add(_service.positionStream.listen(_onPosition));
    _subs.add(_service.durationStream.listen((d) {
      if (d != null) state = state.copyWith(duration: d);
    }));
    _subs.add(_service.playbackEventStream.listen((_) {}, onError: (Object _, StackTrace __) {
      state = state.copyWith(error: _errorMessage, loading: false);
    }));
  }

  void _onPosition(Duration p) {
    if (state.book == null) return;
    state = state.copyWith(position: p);

    final end = _sleepEndPosition;
    if (end != null && p >= end) {
      _clearSleep();
      unawaited(_service.pause());
    }

    if (state.playing && DateTime.now().difference(_lastSave) > const Duration(seconds: 15)) {
      _saveProgress();
    }
  }

  void _onCompleted() {
    _clearSleep();
    _saveProgress(completed: true);
    state = state.copyWith(playing: false);
  }

  void _saveProgress({bool completed = false}) {
    final book = state.book;
    final uid = _uid();
    if (book == null || uid == null) return;
    _lastSave = DateTime.now();
    final duration = state.duration > Duration.zero ? state.duration : book.duration;
    unawaited(_progress
        .save(
          uid: uid,
          contentId: book.id,
          contentType: AppConstants.audioBookType,
          positionSeconds: state.position.inSeconds,
          durationSeconds: duration.inSeconds,
          completed: completed,
        )
        .catchError((Object _) {}));
  }

  /// Charge un livre. Si c'est déjà le livre courant, ne recharge pas.
  Future<void> open(BookModel book, {Duration? startAt, bool autoPlay = true}) async {
    final url = book.audioUrl;
    if (url == null || url.isEmpty) {
      state = state.copyWith(error: 'Ce contenu n’a pas de version audio.');
      return;
    }
    try {
      if (state.book?.id != book.id) {
        _saveProgress();
        _clearSleep();
        final start = startAt ?? Duration.zero;
        state = state.copyWith(
          book: book,
          loading: true,
          position: start,
          duration: book.duration,
          clearError: true,
        );
        await _service.load(url, initialPosition: start);
      } else if (startAt != null) {
        await seek(startAt);
      }
      if (autoPlay) unawaited(_service.play());
    } catch (_) {
      state = state.copyWith(clearBook: true, playing: false, loading: false, error: _errorMessage);
    }
  }

  Future<void> togglePlay() async {
    if (state.book == null) return;
    if (state.playing) {
      await _service.pause();
    } else {
      unawaited(_service.play());
    }
  }

  Future<void> seek(Duration target) async {
    final max = state.duration > Duration.zero ? state.duration : (state.book?.duration ?? target);
    var clamped = target < Duration.zero ? Duration.zero : target;
    if (clamped > max) clamped = max;
    state = state.copyWith(position: clamped);
    await _service.seek(clamped);
  }

  Future<void> skip(Duration delta) => seek(state.position + delta);

  Future<void> playChapter(BookModel book, int index) {
    if (index < 0 || index >= book.chapters.length) return Future.value();
    return open(book, startAt: book.chapters[index].start);
  }

  Future<void> nextChapter() async {
    final book = state.book;
    if (book == null) return;
    final i = book.chapterIndexAt(state.position);
    if (i >= 0 && i + 1 < book.chapters.length) await seek(book.chapters[i + 1].start);
  }

  Future<void> previousChapter() async {
    final book = state.book;
    if (book == null) return;
    final i = book.chapterIndexAt(state.position);
    if (i < 0) return;
    // Après 3 s de lecture, on revient d'abord au début du chapitre courant.
    final startOfCurrent = book.chapters[i].start;
    if (state.position - startOfCurrent > const Duration(seconds: 3) || i == 0) {
      await seek(startOfCurrent);
    } else {
      await seek(book.chapters[i - 1].start);
    }
  }

  Future<void> setSpeed(double speed) async {
    await _service.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }

  void setSleep(SleepTimerOption option) {
    _clearSleep();
    if (option == SleepTimerOption.off) return;

    final minutes = option.minutes;
    if (minutes != null) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        _clearSleep();
        unawaited(_service.pause());
      });
    } else if (option == SleepTimerOption.endOfChapter) {
      final book = state.book;
      if (book == null) return;
      final i = book.chapterIndexAt(state.position);
      _sleepEndPosition = (i >= 0 && i + 1 < book.chapters.length)
          ? book.chapters[i + 1].start
          : (state.duration > Duration.zero ? state.duration : book.duration);
    }
    state = state.copyWith(sleep: option);
  }

  void _clearSleep() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEndPosition = null;
    if (state.sleep != SleepTimerOption.off) {
      state = state.copyWith(sleep: SleepTimerOption.off);
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> stop() async {
    _saveProgress();
    _clearSleep();
    await _service.stop();
    state = state.copyWith(clearBook: true, playing: false, loading: false, position: Duration.zero);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _sleepTimer?.cancel();
    super.dispose();
  }
}

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();
  ref.onDispose(service.dispose);
  return service;
});

/// Contrôleur audio applicatif unique (jamais auto-disposé).
final audioControllerProvider = StateNotifierProvider<AudioController, AudioState>((ref) {
  final controller = AudioController(
    service: ref.watch(audioPlayerServiceProvider),
    progressRepository: ref.watch(progressRepositoryProvider),
    uidReader: () => ref.read(uidProvider),
  );
  // Déconnexion : on arrête la lecture.
  ref.listen<String?>(uidProvider, (prev, next) {
    if (next == null && prev != null) controller.stop();
  });
  return controller;
});
