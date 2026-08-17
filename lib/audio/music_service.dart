import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

import 'music_catalog.dart';

class MusicService with WidgetsBindingObserver {
  MusicService._();
  static final MusicService instance = MusicService._();

  final AudioPlayer _player = AudioPlayer();
  bool _ready = false;
  bool _wanted = true;
  bool _observing = false;
  String _trackId = MusicCatalog.defaultId;
  Future<void> _gate = Future.value();

  String get trackId => _trackId;
  bool get wanted => _wanted;

  static const _volume = 1.0;

  Future<void> init({required bool enabled, required String trackId}) async {
    if (_ready) return;
    _wanted = enabled;
    _trackId = MusicCatalog.byId(trackId).id;
    await _player.setLoopMode(LoopMode.one);
    await _player.setVolume(_volume);
    _ready = true;
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    if (_wanted) await _ensurePlaying();
  }

  Future<void> setEnabled(bool on) {
    return _run(() async {
      _wanted = on;
      if (!_ready) return;
      if (on) {
        await _ensurePlaying();
      } else {
        await _player.stop();
      }
    });
  }

  Future<void> setTrack(String id) {
    return _run(() async {
      _trackId = MusicCatalog.byId(id).id;
      _wanted = true;
      if (!_ready) return;
      await _loadAndPlay(_trackId);
    });
  }

  Future<void> _ensurePlaying() async {
    if (!_wanted || !_ready) return;
    if (_player.playing) return;
    if (_player.audioSource != null &&
        _player.processingState != ProcessingState.idle &&
        _player.processingState != ProcessingState.completed) {
      await _player.play();
      if (!_wanted) await _player.stop();
      return;
    }
    await _loadAndPlay(_trackId);
  }

  Future<void> _loadAndPlay(String id) async {
    if (!_wanted) return;
    final track = MusicCatalog.byId(id);
    try {
      await _player.setAsset(track.asset);
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(_volume);
      if (!_wanted) {
        await _player.stop();
        return;
      }
      await _player.play();
      if (!_wanted) await _player.stop();
    } catch (_) {
      // Missing asset or codec issue — keep the app running.
    }
  }

  Future<void> _run(Future<void> Function() job) {
    final next = _gate.then((_) => job());
    _gate = next.catchError((_) {});
    return next;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_player.playing) _player.pause();
    } else if (state == AppLifecycleState.resumed && _wanted) {
      _ensurePlaying();
    }
  }
}
