import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Enveloppe unique autour de just_audio. Une seule instance par application.
class AudioPlayerService {
  AudioPlayerService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  StreamSubscription<void>? _noisySub;
  bool _sessionReady = false;

  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlaybackEvent> get playbackEventStream => _player.playbackEventStream;
  double get speed => _player.speed;

  Future<void> _ensureSession() async {
    if (_sessionReady) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    // Casque débranché : on met en pause.
    _noisySub = session.becomingNoisyEventStream.listen((_) => _player.pause());
    _sessionReady = true;
  }

  Future<Duration?> load(String url, {Duration initialPosition = Duration.zero}) async {
    await _ensureSession();
    return _player.setUrl(url, initialPosition: initialPosition);
  }

  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> stop() => _player.stop();
  Future<void> seek(Duration position) => _player.seek(position);
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  Future<void> dispose() async {
    await _noisySub?.cancel();
    await _player.dispose();
  }
}
