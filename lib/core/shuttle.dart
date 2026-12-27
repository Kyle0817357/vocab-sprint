/// Builds the 7-word shuttle (折返跑) review sequence.
///
/// Indices are 1-based within the group. For a full group of 7 the sequence is:
/// 1-2-1-2-3-2-1-…-2-3-4-5-6-7 then shuttle 4–7 (7-6-5-4-5-6-7)
/// then a full pass 7-1-7.
List<int> buildShuttleSequence(int groupSize) {
  if (groupSize <= 0) {
    return const [];
  }
  if (groupSize == 1) {
    return const [1];
  }

  final sequence = <int>[1];
  final growUntil = groupSize < 7 ? groupSize : 6;

  for (var n = 2; n <= growUntil; n++) {
    for (var i = 2; i <= n; i++) {
      sequence.add(i);
    }
    for (var i = n - 1; i >= 1; i--) {
      sequence.add(i);
    }
  }

  if (groupSize >= 7) {
    for (var i = 2; i <= 7; i++) {
      sequence.add(i);
    }
    // Shuttle back across words 4–7: 7-6-5-4-5-6-7
    sequence.addAll(const [6, 5, 4, 5, 6, 7]);
    // Full group pass 7 → 1 → 7
    sequence.addAll(const [6, 5, 4, 3, 2, 1, 2, 3, 4, 5, 6, 7]);
  } else {
    for (var i = 1; i <= groupSize; i++) {
      sequence.add(i);
    }
  }

  return sequence;
}

/// Maps a 1-based shuttle sequence onto the group's words.
List<T> materializeShuttle<T>(List<T> groupWords) {
  final sequence = buildShuttleSequence(groupWords.length);
  return [
    for (final index in sequence) groupWords[index - 1],
  ];
}
