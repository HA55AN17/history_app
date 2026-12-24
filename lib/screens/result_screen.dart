import 'package:flutter/material.dart';

import '../data/models.dart';
import '../widgets/centered_body.dart';
import 'quiz_screen.dart';

/// شاشة النتيجة النهائية بعد الإجابة عن الأسئلة العشرة.
class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final ScoreStats stats;
  final bool isNewBest;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.stats,
    this.isNewBest = false,
  });

  ({String title, String message, IconData icon, Color color}) get _tier {
    final ratio = score / total;
    if (ratio >= 0.9) {
      return (
        title: 'ممتاز!',
        message: 'أنت حارس الذاكرة! تعرف تاريخ بلدك جيدًا، فانقله إلى أصدقائك وعائلتك.',
        icon: Icons.emoji_events,
        color: const Color(0xFFF9A825),
      );
    }
    if (ratio >= 0.7) {
      return (
        title: 'جيد جدًا',
        message: 'أنت مستكشف متمكن. راجع قسم المواقع لتصل إلى العلامة الكاملة.',
        icon: Icons.thumb_up,
        color: const Color(0xFF2E7D32),
      );
    }
    if (ratio >= 0.5) {
      return (
        title: 'جيد',
        message: 'بداية جيدة. اقرأ عن المواقع التي أخطأت فيها، ثم جرّب مرة أخرى.',
        icon: Icons.explore,
        color: const Color(0xFF0288D1),
      );
    }
    return (
      title: 'حاول مجددًا',
      message: 'ابدأ بقسم المواقع والفيلم القصير، وستعرف إجابات أكثر في المرة القادمة.',
      icon: Icons.refresh,
      color: const Color(0xFFE64A19),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tier = _tier;

    return Scaffold(
      appBar: AppBar(
        title: const Text('النتيجة'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: CenteredBody(
          maxWidth: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: score / total),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => CircularProgressIndicator(
                            value: value,
                            strokeWidth: 12,
                            color: tier.color,
                            backgroundColor: tier.color.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tier.icon, color: tier.color, size: 36),
                          Text(
                            '$score/$total',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tier.title,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold, color: tier.color),
              ),
              const SizedBox(height: 8),
              Text(
                tier.message,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.6),
              ),
              if (isNewBest) ...[
                const SizedBox(height: 12),
                const Center(
                  child: Chip(
                    avatar: Icon(Icons.auto_awesome, size: 18),
                    label: Text('رقم قياسي جديد!'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat(label: 'أفضل نتيجة', value: '${stats.best}/$total'),
                    _Stat(label: 'عدد الألعاب', value: '${stats.games}'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
                ),
                icon: const Icon(Icons.replay),
                label: const Text('العب مرة أخرى'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('العودة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
