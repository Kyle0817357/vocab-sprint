/// Pedagogical structure constants for Vocab Sprint.
class VocabStructure {
  static const int groupSize = 7;
  static const int groupsPerUnit = 4;
  static const int unitSize = groupSize * groupsPerUnit; // 28
  static const int unitsPerLesson = 6;
  static const int lessonSize = unitSize * unitsPerLesson; // 168
  static const int shuffleScales = 5;
  static const List<int> progressiveShuffleSizes = [7, 14, 28, 42, 84];
}

/// Eight spaced-repetition intervals used by the offline scheduler.
class ReviewIntervals {
  static const List<Duration> all = [
    Duration(minutes: 5),
    Duration(minutes: 30),
    Duration(hours: 12),
    Duration(days: 1),
    Duration(days: 2),
    Duration(days: 4),
    Duration(days: 7),
    Duration(days: 15),
  ];

  static const List<String> labels = [
    '5m',
    '30m',
    '12h',
    '1d',
    '2d',
    '4d',
    '7d',
    '15d',
  ];
}
