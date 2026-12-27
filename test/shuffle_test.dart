import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/grouping.dart';
import 'package:vocab_sprint/core/shuffle_drill.dart';
import 'package:vocab_sprint/data/models.dart';

List<VocabWord> wordsOf(int count) {
  return [
    for (var i = 0; i < count; i++)
      VocabWord(id: 'w$i', english: 'word$i', chinese: '义$i', order: i),
  ];
}

void main() {
  const selector = ProgressiveShuffleSelector();

  test('selects progressive windows of 7, 14, 28, 42, and 84', () {
    final words = wordsOf(84);
    expect(
      selector.window(
        orderedWords: words,
        scale: ShuffleScale.seven,
        anchorIndex: 6,
      ),
      hasLength(7),
    );
    expect(
      selector.window(
        orderedWords: words,
        scale: ShuffleScale.fourteen,
        anchorIndex: 13,
      ),
      hasLength(14),
    );
    expect(
      selector.window(
        orderedWords: words,
        scale: ShuffleScale.twentyEight,
        anchorIndex: 27,
      ),
      hasLength(28),
    );
    expect(
      selector.window(
        orderedWords: words,
        scale: ShuffleScale.fortyTwo,
        anchorIndex: 41,
      ),
      hasLength(42),
    );
    expect(
      selector.window(
        orderedWords: words,
        scale: ShuffleScale.eightyFour,
        anchorIndex: 83,
      ),
      hasLength(84),
    );
  });

  test('structure windows follow group, pair, unit, 42, and 84 blocks', () {
    final structure = buildBankStructure(wordsOf(84));
    expect(
      selector.windowFromStructure(
        structure: structure,
        scale: ShuffleScale.seven,
        groupIndex: 0,
      ),
      hasLength(7),
    );
    expect(
      selector.windowFromStructure(
        structure: structure,
        scale: ShuffleScale.fourteen,
        groupIndex: 1,
      ),
      hasLength(14),
    );
    expect(
      selector.windowFromStructure(
        structure: structure,
        scale: ShuffleScale.twentyEight,
        unitIndex: 0,
      ),
      hasLength(28),
    );
    expect(
      selector.windowFromStructure(
        structure: structure,
        scale: ShuffleScale.fortyTwo,
        unitIndex: 0,
      ),
      hasLength(42),
    );
    expect(
      selector.windowFromStructure(
        structure: structure,
        scale: ShuffleScale.eightyFour,
        unitIndex: 0,
      ),
      hasLength(84),
    );
  });

  test('shuffle keeps the same words and can exclude familiar ids', () {
    final words = wordsOf(7);
    final shuffled = selector.shuffle(words, random: Random(1));
    expect(shuffled.map((w) => w.id).toSet(), words.map((w) => w.id).toSet());

    final filtered = selector.shuffle(
      words,
      random: Random(1),
      excludeIds: {'w0', 'w1'},
    );
    expect(filtered, hasLength(5));
    expect(filtered.any((word) => word.id == 'w0'), isFalse);
  });
}
