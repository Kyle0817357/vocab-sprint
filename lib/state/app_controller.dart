import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../core/grouping.dart';
import '../core/importer.dart';
import '../core/shuffle_drill.dart';
import '../core/spaced_repetition.dart';
import '../data/models.dart';
import '../data/vocab_store.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.store,
    WordBankImporter? importer,
    SpacedRepetitionScheduler? scheduler,
    ProgressiveShuffleSelector? shuffleSelector,
    DateTime Function()? clock,
  })  : importer = importer ?? const WordBankImporter(),
        scheduler = scheduler ?? const SpacedRepetitionScheduler(),
        shuffleSelector = shuffleSelector ?? const ProgressiveShuffleSelector(),
        clock = clock ?? DateTime.now;

  final VocabStore store;
  final WordBankImporter importer;
  final SpacedRepetitionScheduler scheduler;
  final ProgressiveShuffleSelector shuffleSelector;
  final DateTime Function() clock;

  bool loading = true;
  String? error;
  List<WordBank> banks = [];
  WordBank? activeBank;
  List<VocabWord> words = [];
  BankStructure structure = buildBankStructure(const []);
  Map<String, WordState> states = {};
  StudyMode studyMode = StudyMode.selfStudy;
  DashboardStats stats = const DashboardStats(
    totalWords: 0,
    learnedWords: 0,
    familiarCount: 0,
    masteredCount: 0,
    unfamiliarCount: 0,
    unlearnedCount: 0,
    learningCount: 0,
    studyDuration: Duration.zero,
    reviewStreak: 0,
    dueReviewCount: 0,
    mistakeCount: 0,
  );

  DateTime? _sessionStartedAt;
  Set<String> reviewCheckinDays = {};

  Future<void> initialize() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await store.init();
      await _ensureSampleBank();
      await reload();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _ensureSampleBank() async {
    final existing = await store.listBanks();
    if (existing.isNotEmpty) return;
    final json = await rootBundle.loadString('assets/wordbanks/sample_open_bank.json');
    final imported = importer.parseJson(json, fallbackName: 'Open Sample Bank');
    await importBank(imported, source: 'bundled', activate: true);
  }

  Future<void> reload() async {
    banks = await store.listBanks();
    studyMode = await store.studyMode();
    final activeId = await store.activeBankId() ?? (banks.isEmpty ? null : banks.first.id);
    activeBank = activeId == null ? null : await store.getBank(activeId);
    words = activeBank == null ? [] : await store.wordsForBank(activeBank!.id);
    structure = buildBankStructure(words);
    states = await store.loadStates();
    for (final word in words) {
      states.putIfAbsent(word.id, () => WordState(wordId: word.id));
    }
    await _refreshStats();
    loading = false;
    notifyListeners();
  }

  Future<void> _refreshStats() async {
    var familiar = 0;
    var mastered = 0;
    var unfamiliar = 0;
    var unlearned = 0;
    var learned = 0;
    var learning = 0;
    var mistakes = 0;
    final now = clock();
    for (final word in words) {
      final state = states[word.id] ?? WordState(wordId: word.id);
      switch (state.mastery) {
        case WordMastery.familiar:
          familiar += 1;
          learned += 1;
        case WordMastery.mastered:
          mastered += 1;
          learned += 1;
        case WordMastery.unfamiliar:
          unfamiliar += 1;
          learned += 1;
          mistakes += 1;
        case WordMastery.learning:
          learning += 1;
          learned += 1;
          if (state.errorCount > 0) mistakes += 1;
        case WordMastery.unlearned:
          unlearned += 1;
      }
    }
    final due = scheduler.prioritize(
      [for (final word in words) states[word.id] ?? WordState(wordId: word.id)],
      now,
    );
    reviewCheckinDays = await store.reviewCheckinDays();
    stats = DashboardStats(
      totalWords: words.length,
      learnedWords: learned,
      familiarCount: familiar,
      masteredCount: mastered,
      unfamiliarCount: unfamiliar,
      unlearnedCount: unlearned,
      learningCount: learning + mastered,
      studyDuration: await store.totalStudyDuration(),
      reviewStreak: computeStreak(reviewCheckinDays, now),
      dueReviewCount: due.length,
      mistakeCount: mistakes,
    );
  }

  WordState stateOf(String wordId) =>
      states[wordId] ?? WordState(wordId: wordId);

  List<VocabWord> unitWords(int unitIndex) =>
      structure.unitAt(unitIndex)?.words ?? const [];

  List<VocabWord> studyWordsForGroup(int groupIndex) {
    final group = structure.groupAt(groupIndex);
    if (group == null) return const [];
    return [
      for (final word in group.words)
        if (!stateOf(word.id).isFamiliar) word,
    ];
  }

  Future<void> setStudyMode(StudyMode mode) async {
    studyMode = mode;
    await store.setStudyMode(mode);
    notifyListeners();
  }

  Future<void> setActiveBank(String id) async {
    await store.setActiveBankId(id);
    await reload();
  }

  Future<ImportedBank> importFromContent({
    required String content,
    required String filename,
  }) async {
    final imported = importer.parse(content: content, filename: filename);
    if (imported.words.isEmpty) {
      return imported;
    }
    await importBank(imported, source: filename, activate: true);
    await reload();
    return imported;
  }

  Future<void> importBank(
    ImportedBank imported, {
    required String source,
    bool activate = false,
  }) async {
    final bankId = 'bank-${clock().millisecondsSinceEpoch}-${Random().nextInt(9999)}';
    final words = [
      for (var i = 0; i < imported.words.length; i++)
        imported.words[i].copyWith(
          id: '$bankId-$i',
          bankId: bankId,
          order: i,
        ),
    ];
    final bank = WordBank(
      id: bankId,
      name: imported.name,
      source: source,
      createdAt: clock(),
    );
    await store.upsertBank(bank, words);
    if (activate) {
      await store.setActiveBankId(bankId);
    }
  }

  Future<void> setFamiliar(String wordId, bool familiar) async {
    final current = stateOf(wordId);
    final next = familiar
        ? scheduler.markFamiliar(current, clock())
        : scheduler.unmarkFamiliar(current);
    states[wordId] = next;
    await store.saveState(next);
    await _refreshStats();
    notifyListeners();
  }

  Future<void> markLearned(VocabWord word) async {
    final next = scheduler.scheduleAfterLearn(stateOf(word.id), clock());
    states[word.id] = next;
    await store.saveState(next);
    await _refreshStats();
    notifyListeners();
  }

  Future<void> recordShuffleOutcome({
    required VocabWord word,
    required bool correct,
  }) async {
    final now = clock();
    final current = stateOf(word.id);
    final next = correct
        ? scheduler.onReviewSuccess(
            current.mastery == WordMastery.unlearned
                ? scheduler.scheduleAfterLearn(current, now)
                : current,
            now,
          )
        : scheduler.onReviewMiss(current, now);
    states[word.id] = next;
    await store.saveState(next);
    await _refreshStats();
    notifyListeners();
  }

  Future<void> submitUnitCheck({
    required int unitIndex,
    required Set<String> unmasteredIds,
  }) async {
    final now = clock();
    final unit = structure.unitAt(unitIndex);
    if (unit == null) return;
    final updates = <WordState>[];
    for (final word in unit.words) {
      final current = stateOf(word.id);
      if (current.isFamiliar) continue;
      final next = unmasteredIds.contains(word.id)
          ? scheduler.markUnmastered(current, now)
          : scheduler.markMasteredCheck(current, now);
      states[word.id] = next;
      updates.add(next);
    }
    await store.saveStates(updates);
    await _refreshStats();
    notifyListeners();
  }

  List<VocabWord> dueReviewWords() {
    final dueStates = scheduler.prioritize(
      [for (final word in words) stateOf(word.id)],
      clock(),
    );
    final byId = {for (final word in words) word.id: word};
    return [
      for (final state in dueStates)
        if (byId[state.wordId] != null) byId[state.wordId]!,
    ];
  }

  List<VocabWord> mistakeQueue() {
    return [
      for (final word in words)
        if (stateOf(word.id).mastery == WordMastery.unfamiliar ||
            stateOf(word.id).errorCount > 0)
          word,
    ];
  }

  Future<void> completeReview({
    required VocabWord word,
    required bool correct,
  }) async {
    await recordShuffleOutcome(word: word, correct: correct);
    await store.recordReviewCheckin(clock());
    await _refreshStats();
    notifyListeners();
  }

  void beginSession() {
    _sessionStartedAt = clock();
  }

  Future<void> endSession() async {
    final started = _sessionStartedAt;
    if (started == null) return;
    final elapsed = clock().difference(started);
    _sessionStartedAt = null;
    if (elapsed > Duration.zero) {
      await store.addStudyDuration(elapsed);
      await _refreshStats();
      notifyListeners();
    }
  }

  List<VocabWord> shuffleForScale({
    required ShuffleScale scale,
    int groupIndex = 0,
    int unitIndex = 0,
    Random? random,
  }) {
    final window = shuffleSelector.windowFromStructure(
      structure: structure,
      scale: scale,
      groupIndex: groupIndex,
      unitIndex: unitIndex,
    );
    final familiarIds = {
      for (final word in window)
        if (stateOf(word.id).isFamiliar) word.id,
    };
    return shuffleSelector.shuffle(
      window,
      random: random,
      excludeIds: familiarIds,
    );
  }

  List<int> availableShuffleSizes() {
    return [
      for (final size in VocabStructure.progressiveShuffleSizes)
        if (words.length >= size || words.isNotEmpty) size,
    ];
  }
}
