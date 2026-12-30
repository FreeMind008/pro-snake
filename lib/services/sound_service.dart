import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'storage_service.dart';

class SoundService {
  SoundService(this._storage);

  final StorageService _storage;
  final Map<String, AudioPlayer> _players = {};

  static const List<String> _effects = [
    'tap',
    'eat',
    'golden',
    'powerup',
    'shield',
    'levelup',
    'star',
    'gameover',
  ];

  void _play(String name) {
    if (!_storage.soundEnabled) return;
    try {
      final player = _players.putIfAbsent(name, () => AudioPlayer());
      player.stop().then((_) {
        player.play(
          AssetSource('sounds/$name.wav'),
          mode: PlayerMode.lowLatency,
          volume: 0.75,
        );
      }).catchError((_) {});
    } catch (_) {
      // Gracefully ignore in test/headless environments without audio devices.
    }
  }

  void _haptic(void Function() fn) {
    if (!_storage.hapticsEnabled) return;
    try {
      fn();
    } catch (_) {}
  }

  void preload() {
    for (final fx in _effects) {
      try {
        final p = AudioPlayer();
        p.setReleaseMode(ReleaseMode.stop);
        _players[fx] = p;
      } catch (_) {}
    }
  }

  void tap() {
    _play('tap');
    _haptic(HapticFeedback.selectionClick);
  }

  void eat() {
    _play('eat');
    _haptic(HapticFeedback.lightImpact);
  }

  void golden() {
    _play('golden');
    _haptic(HapticFeedback.mediumImpact);
  }

  void powerup() {
    _play('powerup');
    _haptic(HapticFeedback.mediumImpact);
  }

  void shieldSave() {
    _play('shield');
    _haptic(HapticFeedback.heavyImpact);
  }

  void levelUp() {
    _play('levelup');
    _haptic(HapticFeedback.mediumImpact);
  }

  void missionClear() {
    _play('star');
    _haptic(HapticFeedback.heavyImpact);
  }

  void gameOver() {
    _play('gameover');
    _haptic(HapticFeedback.heavyImpact);
  }

  void dispose() {
    for (final p in _players.values) {
      try {
        p.dispose();
      } catch (_) {}
    }
    _players.clear();
  }
}
