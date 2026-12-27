import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/shuttle.dart';

void main() {
  test('builds the canonical 7-word shuttle sequence', () {
    expect(
      buildShuttleSequence(7),
      [
        1, 2, 1, 2, 3, 2, 1, 2, 3, 4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 1,
        2, 3, 4, 5, 6, 5, 4, 3, 2, 1, 2, 3, 4, 5, 6, 7,
        6, 5, 4, 5, 6, 7,
        6, 5, 4, 3, 2, 1, 2, 3, 4, 5, 6, 7,
      ],
    );
  });

  test('starts by introducing word 1 and ends with a full 7-1-7 pass', () {
    final sequence = buildShuttleSequence(7);
    expect(sequence.first, 1);
    expect(sequence.sublist(sequence.length - 13), [7, 6, 5, 4, 3, 2, 1, 2, 3, 4, 5, 6, 7]);
  });

  test('adapts to a short group and still covers every word', () {
    final sequence = buildShuttleSequence(3);
    expect(sequence.toSet(), {1, 2, 3});
    expect(sequence.first, 1);
  });

  test('materializeShuttle maps indices onto words', () {
    final words = ['a', 'b', 'c'];
    final mapped = materializeShuttle(words);
    expect(mapped, isNotEmpty);
    expect(mapped.every(words.contains), isTrue);
  });
}
