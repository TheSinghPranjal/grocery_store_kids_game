import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../game_engine/engine.dart';

enum Music { mainTheme, shop, workshop }

/// Three independent channels: effects, music and ambience. A device without
/// sound must never interrupt play, so failures are swallowed here only.
class AudioService {
  AudioService({this.enabled = true});
  final bool enabled;
  final List<AudioPlayer> _pool = [];
  int _next = 0;
  AudioPlayer? _music, _ambience;
  Music? _track;
  GameSettings _settings = const GameSettings();
  bool _paused = false;

  Future<void> _safe(Future<void> Function() f) async {
    if (!enabled) return;
    try {
      await f();
    } catch (e) {
      if (kDebugMode) debugPrint('audio: $e');
    }
  }

  /// The game never shows a playing position. Without this the plugin asks the
  /// device for it on every frame, for every player.
  AudioPlayer _player() => AudioPlayer()..positionUpdater = null;

  Future<void> start() => _safe(() async {
    await AudioPlayer.global.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers, respectSilence: true).build());
    for (var i = 0; i < 4; i++) {
      _pool.add(_player()..setReleaseMode(ReleaseMode.stop));
    }
    _music = _player();
    _ambience = _player();
    await _music!.setReleaseMode(ReleaseMode.loop);
    await _ambience!.setReleaseMode(ReleaseMode.loop);
  });

  void sfx(String name) {
    if (_settings.sound <= 0 || _pool.isEmpty) return;
    final p = _pool[_next++ % _pool.length];
    unawaited(
      _safe(() async {
        await p.stop();
        await p.play(AssetSource('audio/sfx/sfx_$name.wav'), volume: _settings.sound);
      }),
    );
  }

  void music(Music m) {
    if (_track == m) return;
    _track = m;
    unawaited(_safe(_playTrack));
  }

  Future<void> _playTrack() async {
    if (_music == null || _track == null) return;
    final (song, place) = switch (_track!) {
      Music.mainTheme => ('main_theme', 'district'),
      Music.shop => ('shop', 'shop'),
      Music.workshop => ('workshop', 'shop'),
    };
    if (_settings.music > 0) await _music!.play(AssetSource('audio/music/music_$song.mp3'), volume: _settings.music * .6);
    if (_settings.ambience > 0) await _ambience!.play(AssetSource('audio/ambience/ambience_$place.mp3'), volume: _settings.ambience * .5);
  }

  void apply(GameSettings s) {
    final old = _settings;
    _settings = s;
    unawaited(
      _safe(() async {
        await _music?.setVolume(s.music * .6);
        await _ambience?.setVolume(s.ambience * .5);
        if (s.music <= 0) await _music?.stop();
        if (s.ambience <= 0) await _ambience?.stop();
        if (!_paused && ((old.music <= 0 && s.music > 0) || (old.ambience <= 0 && s.ambience > 0))) await _playTrack();
      }),
    );
  }

  void pause() {
    _paused = true;
    unawaited(
      _safe(() async {
        await _music?.pause();
        await _ambience?.pause();
      }),
    );
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    unawaited(
      _safe(() async {
        if (_settings.music > 0) await _music?.resume();
        if (_settings.ambience > 0) await _ambience?.resume();
      }),
    );
  }

  void dispose() {
    for (final p in [..._pool, ?_music, ?_ambience]) {
      unawaited(p.dispose());
    }
  }
}
