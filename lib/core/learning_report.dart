import '../data/models.dart';

class LearningReportBuilder {
  const LearningReportBuilder();

  List<HardWordEntry> topHardWords({
    required List<VocabWord> words,
    required Map<String, WordState> states,
    int limit = 10,
  }) {
    final ranked = <HardWordEntry>[
      for (final word in words)
        if ((states[word.id]?.errorCount ?? 0) > 0)
          HardWordEntry(
            word: word,
            missCount: states[word.id]!.errorCount,
          ),
    ]..sort((a, b) {
        final byMiss = b.missCount.compareTo(a.missCount);
        if (byMiss != 0) return byMiss;
        return a.word.english.compareTo(b.word.english);
      });
    if (ranked.length <= limit) return ranked;
    return ranked.take(limit).toList(growable: false);
  }

  double accuracy({
    required List<VocabWord> words,
    required Map<String, WordState> states,
  }) {
    var attempts = 0;
    var hits = 0;
    for (final word in words) {
      final state = states[word.id];
      if (state == null || !state.isLearned) continue;
      attempts += 1;
      if (state.errorCount == 0 &&
          (state.isMastered || state.isFamiliar || state.mastery == WordMastery.learning)) {
        hits += 1;
      }
    }
    if (attempts == 0) return 0;
    return hits / attempts;
  }

  String parentSummary({
    required String bankName,
    required DashboardStats stats,
    required List<HardWordEntry> hardWords,
    required double accuracy,
  }) {
    final percent = (accuracy * 100).round();
    final reinforce = hardWords.isEmpty
        ? '暂无高频错词'
        : hardWords
            .map((entry) => '${entry.word.english}（${entry.word.chinese}，错 ${entry.missCount} 次）')
            .join('、');
    return [
      '【Vocab Sprint 学情反馈】',
      '词库：$bankName',
      '已学：${stats.learnedWords} / ${stats.totalWords}',
      '掌握：${stats.masteredCount}  ·  熟词：${stats.familiarCount}  ·  待巩固：${stats.unfamiliarCount}',
      '正确率：$percent%  ·  连续打卡：${stats.reviewStreak} 天',
      '学习时长：${_duration(stats.studyDuration)}',
      '需强化：$reinforce',
      '建议：先复习错词，再推进下一组 7 词教学。',
    ].join('\n');
  }

  String _duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) return '$hours小时$minutes分';
    if (duration.inMinutes > 0) return '${duration.inMinutes}分';
    return '${duration.inSeconds}秒';
  }
}
