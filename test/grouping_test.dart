import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/grouping.dart';
import 'package:vocab_sprint/data/models.dart';

List<VocabWord> wordsOf(int count) {
  return [
    for (var i = 0; i < count; i++)
      VocabWord(
        id: 'w$i',
        english: 'word$i',
        chinese: '义$i',
        order: i,
      ),
  ];
}

void main() {
  test('groups 84 words into 12 groups, 3 units, and 1 partial lesson', () {
    final structure = buildBankStructure(wordsOf(84));
    expect(structure.groups, hasLength(12));
    expect(structure.units, hasLength(3));
    expect(structure.lessons, hasLength(1));
    expect(structure.groups.every((group) => group.words.length == 7), isTrue);
    expect(structure.units.every((unit) => unit.words.length == 28), isTrue);
    expect(structure.lessons.first.words, hasLength(84));
  });

  test('groups 168 words into a complete 7-28-168 lesson', () {
    final structure = buildBankStructure(wordsOf(168));
    expect(structure.groups, hasLength(24));
    expect(structure.units, hasLength(6));
    expect(structure.lessons, hasLength(1));
    expect(structure.lessons.first.words, hasLength(168));
  });

  test('keeps a remainder group when the bank is not a multiple of 7', () {
    final structure = buildBankStructure(wordsOf(10));
    expect(structure.groups, hasLength(2));
    expect(structure.groups.first.words, hasLength(7));
    expect(structure.groups.last.words, hasLength(3));
    expect(structure.units, hasLength(1));
  });
}
