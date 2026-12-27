import 'dart:math';

import '../data/models.dart';
import 'constants.dart';
import 'grouping.dart';

enum ShuffleScale {
  seven(7),
  fourteen(14),
  twentyEight(28),
  fortyTwo(42),
  eightyFour(84);

  const ShuffleScale(this.size);
  final int size;

  static ShuffleScale fromSize(int size) {
    return ShuffleScale.values.firstWhere(
      (scale) => scale.size == size,
      orElse: () => ShuffleScale.seven,
    );
  }
}

/// Selects the study window for a progressive shuffle scale, then randomizes it.
class ProgressiveShuffleSelector {
  const ProgressiveShuffleSelector();

  /// Words that belong to the pedagogical window for [scale] ending at
  /// [anchorIndex] in the ordered bank (0-based, inclusive).
  List<VocabWord> window({
    required List<VocabWord> orderedWords,
    required ShuffleScale scale,
    required int anchorIndex,
  }) {
    if (orderedWords.isEmpty) {
      return const [];
    }
    final end = anchorIndex.clamp(0, orderedWords.length - 1) + 1;
    final start = max(0, end - scale.size);
    return orderedWords.sublist(start, end);
  }

  /// Window derived from bank structure rather than a raw index.
  List<VocabWord> windowFromStructure({
    required BankStructure structure,
    required ShuffleScale scale,
    int groupIndex = 0,
    int unitIndex = 0,
  }) {
    switch (scale) {
      case ShuffleScale.seven:
        return structure.groupAt(groupIndex)?.words ?? const [];
      case ShuffleScale.fourteen:
        final first = (groupIndex ~/ 2) * 2;
        return [
          ...?structure.groupAt(first)?.words,
          ...?structure.groupAt(first + 1)?.words,
        ];
      case ShuffleScale.twentyEight:
        return structure.unitAt(unitIndex)?.words ?? const [];
      case ShuffleScale.fortyTwo:
        final startGroup = unitIndex * VocabStructure.groupsPerUnit;
        return [
          for (var i = 0; i < 6; i++) ...?structure.groupAt(startGroup + i)?.words,
        ];
      case ShuffleScale.eightyFour:
        final startUnit = (unitIndex ~/ 3) * 3;
        return [
          for (var i = 0; i < 3; i++) ...?structure.unitAt(startUnit + i)?.words,
        ];
    }
  }

  List<VocabWord> shuffle(
    List<VocabWord> words, {
    Random? random,
    Set<String> excludeIds = const {},
  }) {
    final pool = [
      for (final word in words)
        if (!excludeIds.contains(word.id)) word,
    ];
    final rng = random ?? Random();
    pool.shuffle(rng);
    return pool;
  }

  List<VocabWord> selectAndShuffle({
    required List<VocabWord> orderedWords,
    required ShuffleScale scale,
    required int anchorIndex,
    Random? random,
    Set<String> excludeIds = const {},
  }) {
    return shuffle(
      window(
        orderedWords: orderedWords,
        scale: scale,
        anchorIndex: anchorIndex,
      ),
      random: random,
      excludeIds: excludeIds,
    );
  }
}
