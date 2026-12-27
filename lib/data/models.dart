enum WordMastery {
  unlearned,
  familiar,
  learning,
  mastered,
  unfamiliar,
}

enum StudyMode { tutor, selfStudy }

class VocabWord {
  const VocabWord({
    required this.id,
    required this.english,
    required this.chinese,
    this.phonetic,
    this.audio,
    this.tag,
    this.order = 0,
    this.bankId = '',
    this.unit,
    this.group,
  });

  final String id;
  final String english;
  final String chinese;
  final String? phonetic;
  final String? audio;
  final String? tag;
  final int order;
  final String bankId;
  final int? unit;
  final int? group;

  VocabWord copyWith({
    String? id,
    String? english,
    String? chinese,
    String? phonetic,
    String? audio,
    String? tag,
    int? order,
    String? bankId,
    int? unit,
    int? group,
  }) {
    return VocabWord(
      id: id ?? this.id,
      english: english ?? this.english,
      chinese: chinese ?? this.chinese,
      phonetic: phonetic ?? this.phonetic,
      audio: audio ?? this.audio,
      tag: tag ?? this.tag,
      order: order ?? this.order,
      bankId: bankId ?? this.bankId,
      unit: unit ?? this.unit,
      group: group ?? this.group,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'bank_id': bankId,
        'english': english,
        'chinese': chinese,
        'phonetic': phonetic,
        'audio': audio,
        'tag': tag,
        'sort_order': order,
        'unit': unit,
        'group_no': group,
      };

  factory VocabWord.fromMap(Map<String, Object?> map) {
    return VocabWord(
      id: map['id']! as String,
      bankId: (map['bank_id'] as String?) ?? '',
      english: map['english']! as String,
      chinese: map['chinese']! as String,
      phonetic: map['phonetic'] as String?,
      audio: map['audio'] as String?,
      tag: map['tag'] as String?,
      order: (map['sort_order'] as int?) ?? 0,
      unit: map['unit'] as int?,
      group: (map['group_no'] as int?) ?? (map['group'] as int?),
    );
  }
}

class WordBank {
  const WordBank({
    required this.id,
    required this.name,
    required this.source,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String source;
  final DateTime createdAt;

  bool get isBundled => source.startsWith('bundled');
}

class BankOverview {
  const BankOverview({
    required this.bank,
    required this.wordCount,
    required this.masteredCount,
  });

  final WordBank bank;
  final int wordCount;
  final int masteredCount;

  double get masteryPercent =>
      wordCount == 0 ? 0 : masteredCount / wordCount;
}

class WordState {
  const WordState({
    required this.wordId,
    this.mastery = WordMastery.unlearned,
    this.srsStage = 0,
    this.nextReviewAt,
    this.errorCount = 0,
    this.lastReviewedAt,
    this.learnedAt,
  });

  final String wordId;
  final WordMastery mastery;
  final int srsStage;
  final DateTime? nextReviewAt;
  final int errorCount;
  final DateTime? lastReviewedAt;
  final DateTime? learnedAt;

  bool get isFamiliar => mastery == WordMastery.familiar;
  bool get isMastered => mastery == WordMastery.mastered;
  bool get isUnfamiliar =>
      mastery == WordMastery.unfamiliar || mastery == WordMastery.learning;
  bool get isLearned =>
      mastery == WordMastery.learning ||
      mastery == WordMastery.mastered ||
      mastery == WordMastery.unfamiliar ||
      mastery == WordMastery.familiar;

  WordState copyWith({
    WordMastery? mastery,
    int? srsStage,
    DateTime? nextReviewAt,
    bool clearNextReview = false,
    int? errorCount,
    DateTime? lastReviewedAt,
    DateTime? learnedAt,
  }) {
    return WordState(
      wordId: wordId,
      mastery: mastery ?? this.mastery,
      srsStage: srsStage ?? this.srsStage,
      nextReviewAt: clearNextReview ? null : (nextReviewAt ?? this.nextReviewAt),
      errorCount: errorCount ?? this.errorCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      learnedAt: learnedAt ?? this.learnedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'word_id': wordId,
        'mastery': mastery.name,
        'srs_stage': srsStage,
        'next_review_at': nextReviewAt?.millisecondsSinceEpoch,
        'error_count': errorCount,
        'last_reviewed_at': lastReviewedAt?.millisecondsSinceEpoch,
        'learned_at': learnedAt?.millisecondsSinceEpoch,
      };

  factory WordState.fromMap(Map<String, Object?> map) {
    DateTime? ts(Object? value) {
      if (value == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(value as int);
    }

    return WordState(
      wordId: map['word_id']! as String,
      mastery: WordMastery.values.firstWhere(
        (m) => m.name == map['mastery'],
        orElse: () => WordMastery.unlearned,
      ),
      srsStage: (map['srs_stage'] as int?) ?? 0,
      nextReviewAt: ts(map['next_review_at']),
      errorCount: (map['error_count'] as int?) ?? 0,
      lastReviewedAt: ts(map['last_reviewed_at']),
      learnedAt: ts(map['learned_at']),
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalWords,
    required this.learnedWords,
    required this.familiarCount,
    required this.masteredCount,
    required this.unfamiliarCount,
    required this.unlearnedCount,
    required this.learningCount,
    required this.studyDuration,
    required this.reviewStreak,
    required this.dueReviewCount,
    required this.mistakeCount,
  });

  final int totalWords;
  final int learnedWords;
  final int familiarCount;
  final int masteredCount;
  final int unfamiliarCount;
  final int unlearnedCount;
  final int learningCount;
  final Duration studyDuration;
  final int reviewStreak;
  final int dueReviewCount;
  final int mistakeCount;
}

class ShuffleResult {
  const ShuffleResult({
    required this.asked,
    required this.correct,
    required this.missedWordIds,
  });

  final int asked;
  final int correct;
  final List<String> missedWordIds;

  double get accuracy => asked == 0 ? 0 : correct / asked;
}

class ImportIssue {
  const ImportIssue(this.message, {this.row});
  final String message;
  final int? row;
}

class ImportedBank {
  const ImportedBank({
    required this.name,
    required this.words,
    this.issues = const [],
    this.duplicateWords = const [],
    this.hadBom = false,
    this.delimiter = ',',
    this.format = 'csv',
  });

  final String name;
  final List<VocabWord> words;
  final List<ImportIssue> issues;
  final List<String> duplicateWords;
  final bool hadBom;
  final String delimiter;
  final String format;

  List<VocabWord> get previewRows => words.take(5).toList(growable: false);
  int get validCount => words.length;
  int get duplicateCount => duplicateWords.length;
  int get malformedCount => issues.where((issue) => issue.row != null).length;
}

class SpeechSettings {
  const SpeechSettings({
    this.rate = 1.0,
    this.autoPlayOnReveal = false,
  });

  final double rate;
  final bool autoPlayOnReveal;

  SpeechSettings copyWith({double? rate, bool? autoPlayOnReveal}) {
    return SpeechSettings(
      rate: rate ?? this.rate,
      autoPlayOnReveal: autoPlayOnReveal ?? this.autoPlayOnReveal,
    );
  }
}

class HardWordEntry {
  const HardWordEntry({
    required this.word,
    required this.missCount,
  });

  final VocabWord word;
  final int missCount;
}

class BackupSnapshot {
  const BackupSnapshot({
    required this.exportedAt,
    required this.activeBankId,
    required this.studyMode,
    required this.studyDuration,
    required this.speechSettings,
    required this.reviewCheckins,
    required this.banks,
    required this.words,
    required this.states,
  });

  static const formatId = 'vocab-sprint-backup';
  static const version = 1;

  final DateTime exportedAt;
  final String? activeBankId;
  final StudyMode studyMode;
  final Duration studyDuration;
  final SpeechSettings speechSettings;
  final List<String> reviewCheckins;
  final List<WordBank> banks;
  final List<VocabWord> words;
  final List<WordState> states;
}
