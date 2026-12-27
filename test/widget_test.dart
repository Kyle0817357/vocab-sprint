import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_sprint/app.dart';
import 'package:vocab_sprint/data/models.dart';
import 'package:vocab_sprint/screens/familiar_filter_screen.dart';
import 'package:vocab_sprint/screens/word_check_screen.dart';
import 'package:vocab_sprint/services/speech_service.dart';
import 'package:vocab_sprint/widgets/word_card.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dashboard shows learned vs total counts', (tester) async {
    final controller = await seededController();
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      VocabSprintApp(
        controller: controller,
        speech: SilentSpeechService(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Demo Bank'), findsWidgets);
    expect(find.byKey(const Key('dashboard-progress')), findsOneWidget);
    expect(find.textContaining('0 / 28'), findsWidgets);
    expect(find.text('熟词'), findsOneWidget);
    expect(find.text('已学'), findsWidgets);
    expect(find.text('待巩固'), findsOneWidget);
    expect(find.text('未学'), findsOneWidget);
    expect(find.byKey(const Key('checkin-strip')), findsOneWidget);
  });

  testWidgets('familiar-word filter toggles a unit word', (tester) async {
    final controller = await seededController();
    await tester.pumpWidget(
      MaterialApp(
        home: FamiliarFilterScreen(controller: controller, unitIndex: 0),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('familiar-filter-hint')), findsOneWidget);
    expect(find.text('义0'), findsNothing);
    await tester.tap(find.byKey(const Key('familiar-row-word0')));
    await tester.pumpAndSettle();
    expect(find.text('义0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('familiar-word0')));
    await tester.pumpAndSettle();
    expect(controller.stateOf('w0').isFamiliar, isTrue);
    expect(find.textContaining('已选熟词  1'), findsOneWidget);
  });

  testWidgets('three-tap card reveals then hides the meaning', (tester) async {
    final speech = SilentSpeechService();
    const word = VocabWord(id: 'apple', english: 'apple', chinese: '苹果');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ThreeTapWordCard(
            word: word,
            onSpeak: () => speech.speak(word),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('meaning-hidden')), findsOneWidget);
    await tester.tap(find.byKey(const Key('three-tap-card')));
    await tester.pumpAndSettle();
    expect(speech.spoken, ['apple']);
    expect(find.byKey(const Key('meaning-hidden')), findsOneWidget);
    await tester.tap(find.byKey(const Key('three-tap-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('meaning-visible')), findsOneWidget);
    expect(find.text('苹果'), findsOneWidget);
    await tester.tap(find.byKey(const Key('three-tap-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('meaning-hidden')), findsOneWidget);
  });

  testWidgets('word check marks unmastered words and submits', (tester) async {
    final controller = await seededController();
    await tester.pumpWidget(
      MaterialApp(
        home: WordCheckScreen(controller: controller, unitIndex: 0),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word-check-hint')), findsOneWidget);
    await tester.tap(find.byKey(const Key('check-word0')));
    await tester.pumpAndSettle();
    expect(find.text('已选: 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('word-check-submit')));
    await tester.pumpAndSettle();
    expect(controller.stateOf('w0').mastery, WordMastery.unfamiliar);
  });
}
