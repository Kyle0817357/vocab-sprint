import '../data/models.dart';
import 'constants.dart';

class WordGroup {
  const WordGroup({
    required this.index,
    required this.unitIndex,
    required this.words,
  });

  final int index;
  final int unitIndex;
  final List<VocabWord> words;
}

class WordUnit {
  const WordUnit({
    required this.index,
    required this.lessonIndex,
    required this.groups,
  });

  final int index;
  final int lessonIndex;
  final List<WordGroup> groups;

  List<VocabWord> get words =>
      groups.expand((group) => group.words).toList(growable: false);
}

class WordLesson {
  const WordLesson({
    required this.index,
    required this.units,
  });

  final int index;
  final List<WordUnit> units;

  List<VocabWord> get words =>
      units.expand((unit) => unit.words).toList(growable: false);
}

class BankStructure {
  const BankStructure({
    required this.words,
    required this.groups,
    required this.units,
    required this.lessons,
  });

  final List<VocabWord> words;
  final List<WordGroup> groups;
  final List<WordUnit> units;
  final List<WordLesson> lessons;

  WordUnit? unitAt(int index) =>
      index >= 0 && index < units.length ? units[index] : null;

  WordGroup? groupAt(int index) =>
      index >= 0 && index < groups.length ? groups[index] : null;
}

/// Splits an ordered word list into 7 / 28 / 168 pedagogical buckets.
BankStructure buildBankStructure(List<VocabWord> words) {
  final groups = <WordGroup>[];
  for (var i = 0; i < words.length; i += VocabStructure.groupSize) {
    final end = (i + VocabStructure.groupSize).clamp(0, words.length);
    final groupIndex = groups.length;
    groups.add(
      WordGroup(
        index: groupIndex,
        unitIndex: groupIndex ~/ VocabStructure.groupsPerUnit,
        words: words.sublist(i, end),
      ),
    );
  }

  final units = <WordUnit>[];
  for (var i = 0; i < groups.length; i += VocabStructure.groupsPerUnit) {
    final end = (i + VocabStructure.groupsPerUnit).clamp(0, groups.length);
    final unitIndex = units.length;
    units.add(
      WordUnit(
        index: unitIndex,
        lessonIndex: unitIndex ~/ VocabStructure.unitsPerLesson,
        groups: groups.sublist(i, end),
      ),
    );
  }

  final lessons = <WordLesson>[];
  for (var i = 0; i < units.length; i += VocabStructure.unitsPerLesson) {
    final end = (i + VocabStructure.unitsPerLesson).clamp(0, units.length);
    lessons.add(
      WordLesson(
        index: lessons.length,
        units: units.sublist(i, end),
      ),
    );
  }

  return BankStructure(
    words: List<VocabWord>.unmodifiable(words),
    groups: List<WordGroup>.unmodifiable(groups),
    units: List<WordUnit>.unmodifiable(units),
    lessons: List<WordLesson>.unmodifiable(lessons),
  );
}
