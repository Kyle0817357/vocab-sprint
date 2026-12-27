import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/constants.dart';
import 'package:vocab_sprint/core/spaced_repetition.dart';
import 'package:vocab_sprint/data/models.dart';

void main() {
  const scheduler = SpacedRepetitionScheduler();
  final now = DateTime.utc(2026, 12, 27, 8);

  test('exposes the eight review intervals', () {
    expect(ReviewIntervals.all, hasLength(8));
    expect(ReviewIntervals.labels, ['5m', '30m', '12h', '1d', '2d', '4d', '7d', '15d']);
    expect(scheduler.nextReviewAt(now, 0), now.add(const Duration(minutes: 5)));
    expect(scheduler.nextReviewAt(now, 1), now.add(const Duration(minutes: 30)));
    expect(scheduler.nextReviewAt(now, 2), now.add(const Duration(hours: 12)));
    expect(scheduler.nextReviewAt(now, 7), now.add(const Duration(days: 15)));
  });

  test('learning a word schedules the first 5-minute review', () {
    final state = scheduler.scheduleAfterLearn(
      const WordState(wordId: 'apple'),
      now,
    );
    expect(state.mastery, WordMastery.learning);
    expect(state.srsStage, 0);
    expect(state.nextReviewAt, now.add(const Duration(minutes: 5)));
  });

  test('success advances the interval and a miss resets to 5 minutes', () {
    var state = scheduler.scheduleAfterLearn(
      const WordState(wordId: 'apple'),
      now,
    );
    state = scheduler.onReviewSuccess(state, now);
    expect(state.srsStage, 1);
    expect(state.nextReviewAt, now.add(const Duration(minutes: 30)));

    state = scheduler.onReviewMiss(state, now);
    expect(state.mastery, WordMastery.unfamiliar);
    expect(state.srsStage, 0);
    expect(state.errorCount, 1);
    expect(state.nextReviewAt, now.add(const Duration(minutes: 5)));
  });

  test('eight successful reviews mark the word mastered', () {
    var state = scheduler.scheduleAfterLearn(
      const WordState(wordId: 'apple'),
      now,
    );
    for (var i = 0; i < 8; i++) {
      state = scheduler.onReviewSuccess(state, now);
    }
    expect(state.mastery, WordMastery.mastered);
    expect(state.nextReviewAt, isNull);
  });

  test('prioritizes missed and unmastered words', () {
    final missed = scheduler.onReviewMiss(
      const WordState(wordId: 'miss', mastery: WordMastery.learning),
      now.subtract(const Duration(minutes: 10)),
    );
    final later = scheduler.scheduleAfterLearn(
      const WordState(wordId: 'later'),
      now.subtract(const Duration(minutes: 6)),
    );
    final familiar = scheduler.markFamiliar(
      const WordState(wordId: 'known'),
      now,
    );
    final queue = scheduler.prioritize([later, familiar, missed], now);
    expect(queue.map((state) => state.wordId), ['miss', 'later']);
  });
}
