import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_sprint/app.dart';
import 'package:vocab_sprint/core/shuffle_drill.dart';
import 'package:vocab_sprint/screens/familiar_filter_screen.dart';
import 'package:vocab_sprint/screens/report_settings_screen.dart';
import 'package:vocab_sprint/screens/review_screen.dart';
import 'package:vocab_sprint/screens/session_screen.dart';
import 'package:vocab_sprint/screens/shuffle_screen.dart';
import 'package:vocab_sprint/screens/word_check_screen.dart';
import 'package:vocab_sprint/screens/wordbank_manager_screen.dart';
import 'package:vocab_sprint/services/speech_service.dart';
import 'package:vocab_sprint/theme/app_theme.dart';

import 'support.dart';

const phone = Size(412, 915);
const tablet = Size(800, 1280);
const desktop = Size(1280, 800);

Future<void> setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> pumpApp(WidgetTester tester, Size size) async {
  await setViewport(tester, size);
  final controller = await seededController();
  await tester.pumpWidget(
    VocabSprintApp(
      controller: controller,
      speech: SilentSpeechService(),
    ),
  );
  await tester.pumpAndSettle();
}

void expectNoOverflow(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final size in [phone, tablet, desktop]) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('home shell has no overflow at $label', (tester) async {
      await pumpApp(tester, size);
      expectNoOverflow(tester);
      expect(find.text('首页'), findsWidgets);
      if (size.width >= AppBreakpoints.rail) {
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      } else {
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
      }
    });

    testWidgets('learn tab has no overflow at $label', (tester) async {
      await pumpApp(tester, size);
      await tester.tap(find.text('学习').last);
      await tester.pumpAndSettle();
      expect(find.text('学习路径'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('review tab has no overflow at $label', (tester) async {
      await pumpApp(tester, size);
      await tester.tap(find.text('复习').last);
      await tester.pumpAndSettle();
      expect(find.text('间隔复习'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('print tab has no overflow at $label', (tester) async {
      await pumpApp(tester, size);
      await tester.tap(find.text('打印').last);
      await tester.pumpAndSettle();
      expect(find.text('打印中心'), findsOneWidget);
      expect(find.byKey(const Key('print-preview-card')), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('wordbank manager has no overflow at $label', (tester) async {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: WordbankManagerScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wordbank-manager')), findsOneWidget);
      expect(find.text('下载 CSV 模板'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('report settings has no overflow at $label', (tester) async {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: ReportSettingsScreen(
            controller: controller,
            speech: SilentSpeechService(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('report-settings')), findsOneWidget);
      expect(find.text('全部加入强化复习'), findsOneWidget);
      expectNoOverflow(tester);
    });
  }

  for (final size in [phone, desktop]) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('familiar filter flow works at $label', (tester) async {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: FamiliarFilterScreen(controller: controller, unitIndex: 0),
        ),
      );
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
      await tester.tap(find.text('word0'));
      await tester.pumpAndSettle();
      expect(find.text('义0'), findsOneWidget);
      await tester.tap(find.byKey(const Key('familiar-word0')));
      await tester.pumpAndSettle();
      expect(controller.stateOf('w0').isFamiliar, isTrue);
      expect(find.byKey(const Key('familiar-submit')), findsOneWidget);
    });

    testWidgets('word check sticky bar works at $label', (tester) async {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: WordCheckScreen(controller: controller, unitIndex: 0),
        ),
      );
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
      await tester.tap(find.byKey(const Key('check-word1')));
      await tester.pumpAndSettle();
      expect(find.text('已选: 1'), findsOneWidget);
      await tester.tap(find.byKey(const Key('word-check-submit')));
      await tester.pumpAndSettle();
      expect(controller.stateOf('w1').mastery.name, 'unfamiliar');
    });
  }

  testWidgets('session finishes with a summary dialog', (tester) async {
    await setViewport(tester, phone);
    final controller = await seededController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: SessionScreen(
          controller: controller,
          speech: SilentSpeechService(),
          groupIndex: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 80; i++) {
      if (find.text('完成折返跑').evaluate().isNotEmpty) {
        await tester.tap(find.text('完成折返跑'));
        await tester.pumpAndSettle();
        break;
      }
      await tester.tap(find.text('下一步'));
      await tester.pumpAndSettle();
    }
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('下一个'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('查看本组汇总'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session-summary-dialog')), findsOneWidget);
    expect(find.text('已学单词'), findsOneWidget);
    expect(find.text('本次用时'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('session shuttle screen fits phone and desktop', (tester) async {
    for (final size in [phone, desktop]) {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: SessionScreen(
            controller: controller,
            speech: SilentSpeechService(),
            groupIndex: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shuttle-loop')), findsOneWidget);
      expect(find.byKey(const Key('three-tap-card')), findsOneWidget);
      expectNoOverflow(tester);
      await tester.tap(find.text('下一步'));
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
    }
  });

  testWidgets('shuffle drill chips and grading fit phone and desktop',
      (tester) async {
    for (final size in [phone, desktop]) {
      await setViewport(tester, size);
      final controller = await seededController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: ShuffleScreen(
            controller: controller,
            speech: SilentSpeechService(),
            scale: ShuffleScale.seven,
            groupIndex: 0,
            unitIndex: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shuffle-scale-chips')), findsOneWidget);
      expect(find.text('7'), findsWidgets);
      expect(find.text('84'), findsOneWidget);
      expectNoOverflow(tester);
      await tester.tap(find.text('掌握'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shuffle-live-accuracy')), findsOneWidget);
      await tester.tap(find.byKey(const Key('shuffle-scale-14')));
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
    }
  });

  testWidgets('review stage shows audio, reveal, and next interval',
      (tester) async {
    for (final size in [phone, desktop]) {
      await setViewport(tester, size);
      final controller = await seededController();
      await controller.submitUnitCheck(
        unitIndex: 0,
        unmasteredIds: {'w0', 'w1'},
      );
      final speech = SilentSpeechService();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: ReviewScreen(
            controller: controller,
            speech: speech,
            standalone: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review-speak')), findsOneWidget);
      expect(find.byKey(const Key('review-next-interval')), findsOneWidget);
      expect(find.textContaining('记住：下一轮'), findsOneWidget);
      expect(find.textContaining('→'), findsNothing);
      expect(find.textContaining('5m'), findsWidgets);
      expectNoOverflow(tester);
      await tester.tap(find.byKey(const Key('review-speak')));
      await tester.pumpAndSettle();
      expect(speech.spoken, isNotEmpty);
      await tester.tap(find.text('显示答案'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review-meaning-visible')), findsOneWidget);
      await tester.tap(find.text('记住了'));
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
    }
  });
}
