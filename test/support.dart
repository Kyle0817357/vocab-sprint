import 'dart:convert';
import 'dart:io';

import 'package:vocab_sprint/data/memory_store.dart';
import 'package:vocab_sprint/data/models.dart';
import 'package:vocab_sprint/state/app_controller.dart';

Future<AppController> seededController({int wordCount = 28}) async {
  final store = MemoryVocabStore();
  final controller = AppController(
    store: store,
    clock: () => DateTime.utc(2026, 12, 27, 9),
  );
  await store.init();
  final words = [
    for (var i = 0; i < wordCount; i++)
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

/// Seeds the bundled 84-word sample bank with mid-session progress for README shots.
Future<AppController> screenshotController() async {
  final store = MemoryVocabStore();
  final clock = DateTime.utc(2026, 12, 27, 9);
  final controller = AppController(
    store: store,
    clock: () => clock,
  );
  await store.init();

  Future<List<VocabWord>> loadBank(String path, String prefix) async {
    final decoded = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final rawWords = (decoded['words'] as List<dynamic>).cast<Map<String, dynamic>>();
    return [
      for (var i = 0; i < rawWords.length; i++)
        VocabWord(
          id: '$prefix-$i',
          english: (rawWords[i]['english'] ?? rawWords[i]['word'])! as String,
          chinese: (rawWords[i]['chinese'] ?? rawWords[i]['meaning'])! as String,
          phonetic: rawWords[i]['phonetic'] as String?,
          tag: rawWords[i]['tag'] as String?,
          unit: rawWords[i]['unit'] as int?,
          group: rawWords[i]['group'] as int?,
          order: i,
        ),
    ];
  }

  final words = await loadBank('assets/wordbanks/elementary_core.json', 'sample');
  await store.upsertBank(
    WordBank(
      id: 'sample',
      name: '小学核心基础（示例 84 词）',
      source: 'bundled:elementary',
      createdAt: clock,
    ),
    words,
  );
  await store.upsertBank(
    WordBank(
      id: 'middle',
      name: '初中高频核心（示例 84 词）',
      source: 'bundled:middle',
      createdAt: clock.add(const Duration(seconds: 1)),
    ),
    await loadBank('assets/wordbanks/middle_school_core.json', 'middle'),
  );
  await store.upsertBank(
    WordBank(
      id: 'high',
      name: '高中与四级基础（示例 84 词）',
      source: 'bundled:high',
      createdAt: clock.add(const Duration(seconds: 2)),
    ),
    await loadBank('assets/wordbanks/high_school_cet4.json', 'high'),
  );
  await store.setActiveBankId('sample');

  // 14 learning + 5 mastered + 4 unfamiliar + 6 familiar = 29 / 84 ≈ 35%.
  // Familiar words sit in unit 2 so the first shuttle group still shows 7 words.
  for (var i = 0; i < words.length; i++) {
    final id = words[i].id;
    if (i < 14) {
      await store.saveState(
        WordState(
          wordId: id,
          mastery: WordMastery.learning,
          srsStage: 2,
          nextReviewAt: clock.add(const Duration(hours: 12)),
          learnedAt: clock.subtract(const Duration(days: 2)),
        ),
      );
    } else if (i < 19) {
      await store.saveState(
        WordState(
          wordId: id,
          mastery: WordMastery.mastered,
          srsStage: 8,
          learnedAt: clock.subtract(const Duration(days: 10)),
        ),
      );
    } else if (i < 23) {
      await store.saveState(
        WordState(
          wordId: id,
          mastery: WordMastery.unfamiliar,
          srsStage: 0,
          nextReviewAt: clock.subtract(const Duration(minutes: 1)),
          errorCount: i == 19 ? 5 : (i == 20 ? 4 : 2),
          learnedAt: clock.subtract(const Duration(days: 1)),
        ),
      );
    } else if (i >= 28 && i < 34) {
      await store.saveState(
        WordState(
          wordId: id,
          mastery: WordMastery.familiar,
          learnedAt: clock.subtract(const Duration(days: 4)),
        ),
      );
    }
  }

  await store.addStudyDuration(const Duration(minutes: 18));
  await store.recordReviewCheckin(clock.subtract(const Duration(days: 2)));
  await store.recordReviewCheckin(clock.subtract(const Duration(days: 1)));
  await store.recordReviewCheckin(clock);
  await controller.reload();
  controller.loading = false;
  return controller;
}
