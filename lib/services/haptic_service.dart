import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// استخدام وظيفة الاهتزاز في الجهاز: نبضة خفيفة عند الإجابة الصحيحة،
/// واهتزاز أوضح عند الإجابة الخاطئة. لا يحتاج إلى إذن من المستخدم.
class HapticService {
  HapticService._();
  static final HapticService instance = HapticService._();

  /// يمكن للمستخدم إيقاف الاهتزاز من شاشة بداية اللعبة.
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);

  Future<void> answer({required bool correct}) async {
    if (!enabled.value) return;
    try {
      if (correct) {
        await HapticFeedback.mediumImpact();
      } else {
        await HapticFeedback.vibrate();
      }
    } catch (e) {
      debugPrint('Haptic error: $e');
    }
  }
}
