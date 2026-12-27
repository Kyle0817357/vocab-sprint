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
