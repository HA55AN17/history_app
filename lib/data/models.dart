import 'dart:math';

import 'package:flutter/material.dart';

/// موقع أثري يُعرض في شاشة "المواقع".
class HeritageSite {
  final String name;

  /// مسار الرسم داخل assets/images.
  final String image;
  final Color color;
  final String era;
  final String governorate;
  final String summary;
  final List<String> history;
  final List<String> importance;
  final List<String> threats;
  final List<String> howToHelp;

  /// نص البحث المستخدم لفتح الموقع في تطبيق الخرائط.
  final String mapQuery;
  final String sourceName;
  final String sourceUrl;

  const HeritageSite({
    required this.name,
    required this.image,
    required this.color,
    required this.era,
    required this.governorate,
    required this.summary,
    required this.history,
    required this.importance,
    required this.threats,
    required this.howToHelp,
    required this.mapQuery,
    required this.sourceName,
    required this.sourceUrl,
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
