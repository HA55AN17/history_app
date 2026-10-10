import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum Sfx { correct, wrong, finish, tap }

/// تشغيل المؤثرات الصوتية (تصفيق عند الإجابة الصحيحة، إلخ).
/// أي خطأ في تشغيل الصوت لا يوقف التطبيق.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  /// يمكن للمستخدم كتم الأصوات من شاشة اللعبة.
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);

  final Map<Sfx, AudioPlayer> _players = {};

  static const Map<Sfx, String> _files = {
    Sfx.correct: 'sounds/correct.wav',
    Sfx.wrong: 'sounds/wrong.wav',
    Sfx.finish: 'sounds/finish.wav',
    Sfx.tap: 'sounds/tap.wav',
  };

  Future<void> play(Sfx sfx) async {
    if (!enabled.value) return;
    try {
      final player = _players.putIfAbsent(sfx, () => AudioPlayer());
      await player.stop();
      await player.play(AssetSource(_files[sfx]!));
    } catch (e) {
      debugPrint('Sound error: $e');
    }
  }

  Future<void> disposeAll() async {
    for (final p in _players.values) {
      await p.dispose();
    }
    _players.clear();
  }
}
