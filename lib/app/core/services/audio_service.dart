import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AudioService {
  AudioPlayer? _player;

  static const Map<String, String> _assets = {
    'bell': 'assets/sounds/bell.mp3',
    'alarm': 'assets/sounds/alarm.mp3',
    'soft': 'assets/sounds/soft.mp3',
    'focus': 'assets/sounds/focus.mp3',
    'success': 'assets/sounds/success.mp3',
    'chime': 'assets/sounds/chime.mp3',
  };

  Future<void> playSound(String key) async {
    if (key == 'none') return;
    final asset = _assets[key];
    if (asset == null) return;
    try {
      _player ??= AudioPlayer();
      await _player!.setAsset(asset);
      await _player!.play();
    } catch (e) {
      debugPrint('AudioService.playSound error: $e');
    }
  }

  Future<void> playFile(String path) async {
    try {
      _player ??= AudioPlayer();
      await _player!.setFilePath(path);
      await _player!.play();
    } catch (e) {
      debugPrint('AudioService.playFile error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
