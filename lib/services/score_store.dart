import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';

/// حفظ النتائج على الجهاز (أفضل نتيجة، عدد الألعاب، مجموع الإجابات الصحيحة).
class ScoreStore {
  ScoreStore._();

  static const _kBest = 'heritage_best_score';
  static const _kGames = 'heritage_games_played';
  static const _kTotal = 'heritage_total_correct';

  /// تستمع إليها الشاشة الرئيسية لتحديث الإحصائيات مباشرة.
  static final ValueNotifier<ScoreStats> stats =
      ValueNotifier<ScoreStats>(const ScoreStats());

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      stats.value = ScoreStats(
        best: prefs.getInt(_kBest) ?? 0,
        games: prefs.getInt(_kGames) ?? 0,
        totalCorrect: prefs.getInt(_kTotal) ?? 0,
      );
    } catch (e) {
      debugPrint('Could not load scores: $e');
    }
  }

  /// يسجّل نتيجة لعبة منتهية ويعيد الإحصائيات المحدّثة.
  static Future<ScoreStats> record(int score) async {
    final old = stats.value;
    final updated = ScoreStats(
      best: score > old.best ? score : old.best,
      games: old.games + 1,
      totalCorrect: old.totalCorrect + score,
    );
    stats.value = updated;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kBest, updated.best);
      await prefs.setInt(_kGames, updated.games);
      await prefs.setInt(_kTotal, updated.totalCorrect);
    } catch (e) {
      debugPrint('Could not save scores: $e');
    }
    return updated;
  }
}
