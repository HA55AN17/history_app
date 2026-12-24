import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/questions.dart';
import '../services/haptic_service.dart';
import '../services/score_store.dart';
import '../services/sound_service.dart';
import '../widgets/centered_body.dart';
import 'result_screen.dart';

/// اللعبة: 10 أسئلة متعددة الخيارات مع تتبّع النتيجة ومؤثرات صوتية ومرئية.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<Question> _questions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finishing = false;

  Question get _question => _questions[_index];
  bool get _answered => _selected != null;
  bool get _isLast => _index == _questions.length - 1;

  @override
  void initState() {
    super.initState();
    _questions = QuestionBank.pick();
  }

  void _choose(int i) {
    if (_answered) return;
    final correct = i == _question.correctIndex;
    setState(() {
      _selected = i;
      if (correct) _score++;
    });
    SoundService.instance.play(correct ? Sfx.correct : Sfx.wrong);
    HapticService.instance.answer(correct: correct);
  }

  Future<void> _next() async {
    if (!_isLast) {
      setState(() {
        _index++;
        _selected = null;
      });
      return;
    }
    // يمنع تسجيل النتيجة مرتين إذا ضُغط الزر أكثر من مرة.
    if (_finishing) return;
    _finishing = true;
    final isNewBest = _score > ScoreStore.stats.value.best;
    final stats = await ScoreStore.record(_score);
    SoundService.instance.play(Sfx.finish);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          score: _score,
          total: _questions.length,
          stats: stats,
          isNewBest: isNewBest,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final q = _question;

    return Scaffold(
      appBar: AppBar(
        title: Text('السؤال ${_index + 1} من ${_questions.length}'),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: SoundService.instance.enabled,
            builder: (context, on, _) => IconButton(
              tooltip: on ? 'كتم الصوت' : 'تشغيل الصوت',
              icon: Icon(on ? Icons.volume_up : Icons.volume_off),
              onPressed: () => SoundService.instance.enabled.value = !on,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: CenteredBody(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // شريط التقدّم + النتيجة الحالية
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: (_index + (_answered ? 1 : 0)) / _questions.length,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Chip(
                    avatar: const Icon(Icons.star, color: Color(0xFFF9A825), size: 20),
                    label: Text('النتيجة: $_score'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // نص السؤال
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  q.text,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),

              // الخيارات
              for (var i = 0; i < q.options.length; i++)
                _OptionTile(
                  key: ValueKey('option_$i'),
                  text: q.options[i],
                  state: _stateFor(i),
                  onTap: () => _choose(i),
                ),

              // التغذية الراجعة بعد الإجابة
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _answered
                    ? _Feedback(
                        correct: _selected == q.correctIndex,
                        explanation: q.explanation,
                      )
                    : const SizedBox(width: double.infinity),
              ),

              if (_answered) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _next,
                  icon: Icon(_isLast ? Icons.flag : Icons.arrow_forward),
                  label: Text(_isLast ? 'عرض النتيجة' : 'السؤال التالي'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _OptionState _stateFor(int i) {
    if (!_answered) return _OptionState.idle;
    if (i == _question.correctIndex) return _OptionState.correct;
    if (i == _selected) return _OptionState.wrong;
    return _OptionState.disabled;
  }
}

enum _OptionState { idle, correct, wrong, disabled }

class _OptionTile extends StatelessWidget {
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  const _OptionTile({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Color bg = scheme.surface;
    Color border = scheme.outlineVariant;
    IconData? icon;
    Color? iconColor;

    switch (state) {
      case _OptionState.correct:
        bg = const Color(0xFFE8F5E9);
        border = const Color(0xFF2E7D32);
        icon = Icons.check_circle;
        iconColor = const Color(0xFF2E7D32);
        break;
      case _OptionState.wrong:
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFC62828);
        icon = Icons.cancel;
        iconColor = const Color(0xFFC62828);
        break;
      case _OptionState.disabled:
        bg = scheme.surfaceContainerLow;
        break;
      case _OptionState.idle:
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 2),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: state == _OptionState.idle ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, color: iconColor),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  final bool correct;
  final String explanation;

  const _Feedback({required this.correct, required this.explanation});

  @override
  Widget build(BuildContext context) {
    final color = correct ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // أيقونة تكبر بحركة بسيطة عند ظهورها
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(
                correct ? Icons.celebration : Icons.sentiment_dissatisfied,
                color: color,
                size: 34,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correct ? 'إجابة صحيحة! أحسنت' : 'إجابة غير صحيحة',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(explanation, style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
