import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_sprint/app.dart';
import 'package:vocab_sprint/data/memory_store.dart';
import 'package:vocab_sprint/data/models.dart';
import 'package:vocab_sprint/screens/familiar_filter_screen.dart';
import 'package:vocab_sprint/screens/word_check_screen.dart';
import 'package:vocab_sprint/services/speech_service.dart';
import 'package:vocab_sprint/state/app_controller.dart';
import 'package:vocab_sprint/widgets/word_card.dart';

Future<AppController> seededController() async {
  final store = MemoryVocabStore();
  final controller = AppController(
    store: store,
    clock: () => DateTime.utc(2026, 12, 27, 9),
  );
  await store.init();
  final words = [
    for (var i = 0; i < 28; i++)
      VocabWord(
        id: 'w$i',
        english: 'word$i',
        chinese: '义$i',
        phonetic: '/w$i/',
        order: i,
      ),
  ];
  await store.upsertBank(
    WordBank(
      id: 'demo',
      name: 'Demo Bank',
      source: 'test',
      createdAt: DateTime.utc(2026, 12, 27),
    ),
    words,
  );
    await store.setActiveBankId('demo');
    await controller.reload();
    controller.loading = false;
    return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dashboard shows learned vs total counts', (tester) async {
    final controller = await seededController();
    await tester.pumpWidget(
      VocabSprintApp(
        controller: controller,
        speech: SilentSpeechService(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Demo Bank'), findsOneWidget);
    expect(find.byKey(const Key('dashboard-progress')), findsOneWidget);
    expect(find.textContaining('Learned 0 / 28'), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('familiar-word0')));
    await tester.pumpAndSettle();
    expect(controller.stateOf('w0').isFamiliar, isTrue);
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
    expect(find.text('Selected: 1'), findsOneWidget);
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(controller.stateOf('w0').mastery, WordMastery.unfamiliar);
  });
}
