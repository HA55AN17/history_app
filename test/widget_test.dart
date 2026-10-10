import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:history_app/data/issues.dart';
import 'package:history_app/data/questions.dart';
import 'package:history_app/main.dart';
import 'package:history_app/services/sound_service.dart';

void main() {
  setUp(() {
    // لا نشغّل الأصوات الحقيقية في الاختبارات.
    SoundService.instance.enabled.value = false;
  });

  group('بنك الأسئلة', () {
    test('يختار 10 أسئلة بدون تكرار', () {
      final picked = QuestionBank.pick();
      expect(picked.length, kQuestionsPerGame);
      expect(picked.map((q) => q.text).toSet().length, kQuestionsPerGame);
    });

    test('كل سؤال له 4 خيارات وإجابة صحيحة ضمن النطاق', () {
      for (var seed = 0; seed < 20; seed++) {
        for (final q in QuestionBank.pick(random: Random(seed))) {
          expect(q.options.length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });

    test('خلط الخيارات يحافظ على الإجابة الصحيحة', () {
      final all = QuestionBank.pick(count: QuestionBank.size);
      expect(all.length, QuestionBank.size);
      for (final q in all) {
        expect(q.options[q.correctIndex].isNotEmpty, isTrue);
        expect(q.options.toSet().length, q.options.length);
      }
    });
  });

  group('قضايا الاستدامة', () {
    test('كل قضية لها حقائق وإجراءات', () {
      expect(kIssues, isNotEmpty);
      for (final issue in kIssues) {
        expect(issue.facts, isNotEmpty);
        expect(issue.globalActions, isNotEmpty);
        expect(issue.personalActions, isNotEmpty);
      }
    });
  });

  group('الواجهة', () {
    testWidgets('الشاشة الرئيسية تعرض الترحيب وشريط التنقل', (tester) async {
      await tester.pumpWidget(const SustainabilityApp());
      await tester.pumpAndSettle();

      expect(find.text('مرحبًا بك في عالم مستدام'), findsOneWidget);
      expect(find.text('تعلّم'), findsWidgets);
      expect(find.text('اللعبة'), findsWidgets);
    });

    testWidgets('الانتقال إلى قسم تعلّم يعرض القضايا', (tester) async {
      await tester.pumpWidget(const SustainabilityApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('تعلّم').last);
      await tester.pumpAndSettle();

      expect(find.text('تغيّر المناخ'), findsOneWidget);
    });

    testWidgets('اللعبة: الإجابة تُظهر التغذية الراجعة ثم السؤال التالي',
        (tester) async {
      await tester.pumpWidget(const SustainabilityApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('اللعبة').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ابدأ اللعبة'));
      await tester.pumpAndSettle();

      expect(find.text('السؤال 1 من 10'), findsOneWidget);
      expect(find.text('النتيجة: 0'), findsOneWidget);

      // اختر أول خيار (الصحيح أو الخاطئ)، ثم يظهر زر السؤال التالي.
      final firstOption = find.byType(InkWell).first;
      await tester.tap(firstOption);
      await tester.pumpAndSettle();
      expect(find.text('السؤال التالي'), findsOneWidget);

      await tester.ensureVisible(find.text('السؤال التالي'));
      await tester.tap(find.text('السؤال التالي'));
      await tester.pumpAndSettle();
      expect(find.text('السؤال 2 من 10'), findsOneWidget);
    });
  });
}
