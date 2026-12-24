import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_app/data/questions.dart';
import 'package:history_app/data/sites.dart';
import 'package:history_app/main.dart';
import 'package:history_app/services/link_service.dart';
import 'package:history_app/services/score_store.dart';
import 'package:history_app/services/sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    // لا نشغّل الأصوات الحقيقية، ونبدأ كل اختبار بسجل نتائج فارغ.
    SoundService.instance.enabled.value = false;
    SharedPreferences.setMockInitialValues({});
    await ScoreStore.init();
  });

  group('بنك الأسئلة', () {
    test('يختار 10 أسئلة بدون تكرار', () {
      final picked = QuestionBank.pick();
      expect(picked.length, kQuestionsPerGame);
      expect(picked.map((q) => q.text).toSet().length, kQuestionsPerGame);
    });

    test('كل سؤال له 4 خيارات مختلفة وإجابة ضمن النطاق', () {
      for (final q in QuestionBank.pick(count: QuestionBank.size)) {
        expect(q.options.toSet().length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
      }
    });

    test('خلط الخيارات يحافظ على الإجابة الصحيحة', () {
      for (var seed = 0; seed < 20; seed++) {
        final q = QuestionBank.pick(
          count: QuestionBank.size,
          random: Random(seed),
        ).firstWhere((q) => q.text == 'ما الاسم القديم لمدينة جرش؟');
        expect(q.options[q.correctIndex], 'جراسا');
      }
    });
  });

  group('المواقع الأثرية', () {
    test('ستة مواقع على الأقل، ولكل موقع محتوى كامل ورسم ومصدر', () {
      expect(kSites.length, greaterThanOrEqualTo(6));
      for (final site in kSites) {
        expect(site.history, isNotEmpty);
        expect(site.importance, isNotEmpty);
        expect(site.threats, isNotEmpty);
        expect(site.howToHelp, isNotEmpty);
        expect(File(site.image).existsSync(), isTrue, reason: site.image);
        expect(Uri.parse(site.sourceUrl).isScheme('https'), isTrue);
      }
    });

    test('رابط الخريطة يحمل اسم الموقع', () {
      expect(mapUri('Petra Jordan').queryParameters['query'], 'Petra Jordan');
    });
  });

  group('الواجهة', () {
    testWidgets('الشاشة الرئيسية تعرض الترحيب والتنقل', (tester) async {
      await tester.pumpWidget(const HeritageApp());
      await tester.pumpAndSettle();

      expect(find.text('لكل حجر حكاية'), findsOneWidget);
      expect(find.text('المواقع'), findsOneWidget);
      expect(find.text('اللعبة'), findsOneWidget);
    });

    testWidgets('فتح صفحة البترا من قسم المواقع', (tester) async {
      await tester.pumpWidget(const HeritageApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('المواقع'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('البترا'));
      await tester.tap(find.text('البترا'));
      await tester.pumpAndSettle();

      expect(find.text('ما الذي يهدده؟'), findsOneWidget);
    });

    testWidgets('لعبة كاملة من عشرة أسئلة تنتهي بشاشة النتيجة', (tester) async {
      await tester.pumpWidget(const HeritageApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('اللعبة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('ابدأ اللعبة'));
      await tester.tap(find.text('ابدأ اللعبة'));
      await tester.pumpAndSettle();

      for (var i = 1; i <= kQuestionsPerGame; i++) {
        expect(find.text('السؤال $i من $kQuestionsPerGame'), findsOneWidget);
        final option = find.byKey(const ValueKey('option_0'));
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();

        final next = find.text(
          i == kQuestionsPerGame ? 'عرض النتيجة' : 'السؤال التالي',
        );
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }

      expect(find.text('النتيجة'), findsOneWidget);
      expect(ScoreStore.stats.value.games, 1);
    });
  });
}
