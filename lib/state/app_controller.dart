import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/backup_codec.dart';
import '../core/bundled_banks.dart';
import '../core/constants.dart';
import '../core/csv_template.dart';
import '../core/grouping.dart';
import '../core/importer.dart';
import '../core/learning_report.dart';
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
    LearningReportBuilder? reportBuilder,
    BackupCodec? backupCodec,
    DateTime Function()? clock,
  })  : importer = importer ?? const WordBankImporter(),
        scheduler = scheduler ?? const SpacedRepetitionScheduler(),
        shuffleSelector = shuffleSelector ?? const ProgressiveShuffleSelector(),
        reportBuilder = reportBuilder ?? const LearningReportBuilder(),
        backupCodec = backupCodec ?? const BackupCodec(),
        clock = clock ?? DateTime.now;

  final VocabStore store;
  final WordBankImporter importer;
  final SpacedRepetitionScheduler scheduler;
  final ProgressiveShuffleSelector shuffleSelector;
  final LearningReportBuilder reportBuilder;
  final BackupCodec backupCodec;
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
  List<BankOverview> bankOverviews = [];
  SpeechSettings speechSettings = const SpeechSettings();
  List<HardWordEntry> hardWords = [];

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
    final sources = {for (final bank in existing) bank.source};
    var activated = existing.isNotEmpty;
    for (final asset in bundledBankAssets) {
      if (sources.contains(asset.source)) continue;
      // Keep a previously imported v0.1/v0.2 sample bank instead of duplicating it.
      if (asset.source == 'bundled:elementary' &&
          existing.any((bank) => bank.source == 'bundled' || bank.name.contains('示例 84'))) {
        continue;
      }
      final json = await rootBundle.loadString(asset.assetPath);
      final imported = importer.parseJson(json, fallbackName: asset.fallbackName);
      await importBank(imported, source: asset.source, activate: !activated);
      activated = true;
    }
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
    speechSettings = await store.speechSettings();
    await _refreshBankOverviews();
    await _refreshStats();
    loading = false;
    notifyListeners();
  }

  Future<void> _refreshBankOverviews() async {
    final overviews = <BankOverview>[];
    for (final bank in banks) {
      final bankWords = await store.wordsForBank(bank.id);
      var mastered = 0;
      for (final word in bankWords) {
        final state = states[word.id];
        if (state != null && (state.isMastered || state.isFamiliar)) {
          mastered += 1;
        }
      }
      overviews.add(
        BankOverview(
          bank: bank,
          wordCount: bankWords.length,
          masteredCount: mastered,
        ),
      );
    }
    bankOverviews = overviews;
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
    hardWords = reportBuilder.topHardWords(words: words, states: states);
    await _refreshBankOverviews();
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

  ImportedBank previewImport({
    required String content,
    required String filename,
  }) {
    return importer.parse(content: content, filename: filename);
  }

  Future<ImportedBank> importFromContent({
    required String content,
    required String filename,
    String? bankName,
  }) async {
    final imported = importer.parse(content: content, filename: filename);
    if (imported.words.isEmpty) {
      return imported;
    }
    final named = bankName == null || bankName.trim().isEmpty
        ? imported
        : ImportedBank(
            name: bankName.trim(),
            words: imported.words,
            issues: imported.issues,
            duplicateWords: imported.duplicateWords,
            hadBom: imported.hadBom,
            delimiter: imported.delimiter,
            format: imported.format,
          );
    await importBank(named, source: filename, activate: true);
    await reload();
    return named;
  }

  Future<void> confirmImport(ImportedBank imported, {String? bankName}) async {
    if (imported.words.isEmpty) return;
    final named = ImportedBank(
      name: (bankName ?? imported.name).trim().isEmpty
          ? imported.name
          : (bankName ?? imported.name).trim(),
      words: imported.words,
      issues: imported.issues,
      duplicateWords: imported.duplicateWords,
      hadBom: imported.hadBom,
      delimiter: imported.delimiter,
      format: imported.format,
    );
    await importBank(named, source: 'import', activate: true);
    await reload();
  }

  Future<void> deleteCustomBank(String id) async {
    final bank = await store.getBank(id);
    if (bank == null || bank.isBundled) return;
    await store.deleteBank(id);
    await reload();
  }

  String csvTemplate() => const CsvTemplate().build();

  Future<void> updateSpeechSettings(SpeechSettings settings) async {
    speechSettings = SpeechSettings(
      rate: settings.rate.clamp(0.6, 1.2),
      autoPlayOnReveal: settings.autoPlayOnReveal,
    );
    await store.setSpeechSettings(speechSettings);
    notifyListeners();
  }

  Future<String> exportBackupJson() async {
    final snapshot = await store.exportBackup(clock());
    return backupCodec.encode(snapshot);
  }

  Future<void> restoreBackupJson(String content) async {
    final snapshot = backupCodec.decode(content);
    await store.restoreBackup(snapshot);
    await _ensureSampleBank();
    await reload();
  }

  String parentSummaryText() {
    return reportBuilder.parentSummary(
      bankName: activeBank?.name ?? '未选择词库',
      stats: stats,
      hardWords: hardWords,
      accuracy: reportBuilder.accuracy(words: words, states: states),
    );
  }

  Future<void> reinforceHardWords() async {
    final now = clock();
    final updates = <WordState>[];
    for (final entry in hardWords) {
      final current = stateOf(entry.word.id);
      if (current.isFamiliar) continue;
      final next = current.copyWith(
        mastery: current.mastery == WordMastery.unlearned
            ? WordMastery.learning
            : current.mastery,
        nextReviewAt: now,
        lastReviewedAt: now,
      );
      states[entry.word.id] = next;
      updates.add(next);
    }
    await store.saveStates(updates);
    await _refreshStats();
    notifyListeners();
  }

  List<VocabWord> printScopeWords({
    required String scope,
    int unitIndex = 0,
  }) {
    switch (scope) {
      case 'unit':
        return unitWords(unitIndex);
      case 'mistakes':
        final mistakes = mistakeQueue();
        if (mistakes.isNotEmpty) return mistakes;
        return dueReviewWords();
      case 'lesson':
      default:
        return words.take(84).toList();
    }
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
