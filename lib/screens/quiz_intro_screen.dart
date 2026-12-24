import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/questions.dart';
import '../services/haptic_service.dart';
import '../services/score_store.dart';
import '../services/sound_service.dart';
import '../widgets/centered_body.dart';
import 'quiz_screen.dart';

/// شاشة بداية اللعبة: شرح بسيط وزر "ابدأ".
class QuizIntroScreen extends StatelessWidget {
  const QuizIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: CenteredBody(
        maxWidth: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/jerash.png',
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'كم تعرف عن تاريخ الأردن؟',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'أجب عن $kQuestionsPerGame أسئلة اختيار من متعدد. ستسمع تصفيقًا عند كل '
              'إجابة صحيحة، ويهتز الهاتف مع كل إجابة، ثم تظهر نتيجتك في النهاية.',
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 20),
            ValueListenableBuilder<ScoreStats>(
              valueListenable: ScoreStore.stats,
              builder: (context, stats, _) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat(label: 'أفضل نتيجة', value: '${stats.best}/$kQuestionsPerGame'),
                    _Stat(label: 'عدد الألعاب', value: '${stats.games}'),
                    _Stat(label: 'إجابات صحيحة', value: '${stats.totalCorrect}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ToggleTile(
              icon: Icons.volume_up_outlined,
              label: 'الأصوات',
              notifier: SoundService.instance.enabled,
            ),
            _ToggleTile(
              icon: Icons.vibration,
              label: 'الاهتزاز',
              notifier: HapticService.instance.enabled,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              onPressed: () {
                SoundService.instance.play(Sfx.tap);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('ابدأ اللعبة'),
            ),
          ],
        ),
      ),
    );
  }
}

/// مفتاح تشغيل وإيقاف مرتبط بإعداد من إعدادات اللعبة.
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final ValueNotifier<bool> notifier;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, on, _) => SwitchListTile(
        secondary: Icon(icon),
        title: Text(label),
        value: on,
        onChanged: (value) => notifier.value = value,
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
