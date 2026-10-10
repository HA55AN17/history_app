import 'dart:math';

import 'package:flutter/material.dart';

/// قضية استدامة تُعرض في شاشة "تعلّم".
class SustainabilityIssue {
  final String title;
  final IconData icon;
  final Color color;
  final String summary;
  final List<String> facts;
  final List<String> globalActions;
  final List<String> personalActions;

  const SustainabilityIssue({
    required this.title,
    required this.icon,
    required this.color,
    required this.summary,
    required this.facts,
    required this.globalActions,
    required this.personalActions,
  });
}

/// سؤال اختيار من متعدد في اللعبة.
class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  /// يعيد نسخة من السؤال بترتيب خيارات عشوائي مع تحديث رقم الإجابة الصحيحة.
  Question shuffled(Random random) {
    final indexed = List<int>.generate(options.length, (i) => i)
      ..shuffle(random);
    return Question(
      text: text,
      options: [for (final i in indexed) options[i]],
      correctIndex: indexed.indexOf(correctIndex),
      explanation: explanation,
    );
  }
}

/// إحصائيات اللاعب المحفوظة على الجهاز.
class ScoreStats {
  final int best;
  final int games;
  final int totalCorrect;

  const ScoreStats({this.best = 0, this.games = 0, this.totalCorrect = 0});
}
