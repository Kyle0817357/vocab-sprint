import '../data/models.dart';
import 'constants.dart';

/// Offline spaced-repetition scheduler with eight fixed intervals.
class SpacedRepetitionScheduler {
  const SpacedRepetitionScheduler();

  DateTime nextReviewAt(DateTime from, int stage) {
    final clamped = stage.clamp(0, ReviewIntervals.all.length - 1);
    return from.add(ReviewIntervals.all[clamped]);
  }

  /// First schedule after a word is taught.
  WordState scheduleAfterLearn(WordState state, DateTime now) {
    return state.copyWith(
      mastery: WordMastery.learning,
      srsStage: 0,
      nextReviewAt: nextReviewAt(now, 0),
      learnedAt: state.learnedAt ?? now,
      lastReviewedAt: now,
    );
  }

  WordState markFamiliar(WordState state, DateTime now) {
    return state.copyWith(
      mastery: WordMastery.familiar,
      srsStage: ReviewIntervals.all.length,
      clearNextReview: true,
      lastReviewedAt: now,
      learnedAt: state.learnedAt ?? now,
    );
  }

  WordState unmarkFamiliar(WordState state) {
    return WordState(wordId: state.wordId);
  }

  /// Successful recall advances one interval; finishing stage 8 marks mastery.
  WordState onReviewSuccess(WordState state, DateTime now) {
    final nextStage = state.srsStage + 1;
    if (nextStage >= ReviewIntervals.all.length) {
      return state.copyWith(
        mastery: WordMastery.mastered,
        srsStage: ReviewIntervals.all.length,
        clearNextReview: true,
        lastReviewedAt: now,
      );
    }
    return state.copyWith(
      mastery: WordMastery.learning,
      srsStage: nextStage,
      nextReviewAt: nextReviewAt(now, nextStage),
      lastReviewedAt: now,
    );
  }

  /// A miss resets to the first interval and records an error.
  WordState onReviewMiss(WordState state, DateTime now) {
    return state.copyWith(
      mastery: WordMastery.unfamiliar,
      srsStage: 0,
      nextReviewAt: nextReviewAt(now, 0),
      errorCount: state.errorCount + 1,
      lastReviewedAt: now,
      learnedAt: state.learnedAt ?? now,
    );
  }

  WordState markUnmastered(WordState state, DateTime now) {
    return onReviewMiss(state, now);
  }

  WordState markMasteredCheck(WordState state, DateTime now) {
    if (state.mastery == WordMastery.familiar) {
      return state;
    }
    return state.copyWith(
      mastery: state.mastery == WordMastery.unlearned
          ? WordMastery.learning
          : state.mastery,
      lastReviewedAt: now,
    );
  }

  bool isDue(WordState state, DateTime now) {
    if (state.mastery == WordMastery.familiar ||
        state.mastery == WordMastery.unlearned) {
      return false;
    }
    final due = state.nextReviewAt;
    if (due == null) {
      return state.mastery == WordMastery.unfamiliar;
    }
    return !due.isAfter(now);
  }

  /// Missed / unmastered words first, then earlier due times.
  List<WordState> prioritize(List<WordState> states, DateTime now) {
    final due = states.where((state) => isDue(state, now)).toList();
    due.sort((a, b) {
      final aMiss = a.mastery == WordMastery.unfamiliar || a.errorCount > 0;
      final bMiss = b.mastery == WordMastery.unfamiliar || b.errorCount > 0;
      if (aMiss != bMiss) {
        return aMiss ? -1 : 1;
      }
      final errorCmp = b.errorCount.compareTo(a.errorCount);
      if (errorCmp != 0) {
        return errorCmp;
      }
      final aDue = a.nextReviewAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDue = b.nextReviewAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aDue.compareTo(bDue);
    });
    return due;
  }
}
