import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/backup_codec.dart';
import 'package:vocab_sprint/core/importer.dart';
import 'package:vocab_sprint/core/learning_report.dart';
import 'package:vocab_sprint/data/memory_store.dart';
import 'package:vocab_sprint/data/models.dart';
import 'package:vocab_sprint/services/pdf_export.dart';
import 'package:vocab_sprint/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('three built-in 84-word banks are complete and original-shaped', () {
    const importer = WordBankImporter();
    const files = [
      'assets/wordbanks/elementary_core.json',
      'assets/wordbanks/middle_school_core.json',
      'assets/wordbanks/high_school_cet4.json',
    ];
    const names = [
      '小学核心基础（示例 84 词）',
      '初中高频核心（示例 84 词）',
      '高中与四级基础（示例 84 词）',
    ];
    for (var i = 0; i < files.length; i++) {
      final json = File(files[i]).readAsStringSync();
      final bank = importer.parseJson(json);
      expect(bank.name, names[i]);
      expect(bank.words, hasLength(84));
      expect(bank.words.map((word) => word.english.toLowerCase()).toSet(), hasLength(84));
      for (var index = 0; index < bank.words.length; index++) {
        final word = bank.words[index];
        expect(word.phonetic, isNotEmpty);
        expect(word.chinese, isNotEmpty);
        expect(word.unit, index ~/ 28 + 1);
        expect(word.group, index ~/ 7 + 1);
      }
    }
  });

  test('PDF generator writes dictation and strip bytes for both modes', () async {
    final words = [
      for (var i = 0; i < 14; i++)
        VocabWord(
          id: 'w$i',
          english: 'word$i',
          chinese: '义$i',
          phonetic: '/w$i/',
        ),
    ];
    final pdf = PdfExportService();
    final dictation = await pdf.buildDictationSheet(
      words,
      title: '测试默写',
      direction: DictationDirection.chineseToEnglish,
      includeAnswerKey: true,
    );
    final strips = await pdf.buildAntiForgettingStrips(words, title: '测试纸条');
    expect(dictation.length, greaterThan(500));
    expect(strips.length, greaterThan(500));
    expect(utf8.decode(dictation.take(5).toList(), allowMalformed: true), startsWith('%PDF'));
    expect(utf8.decode(strips.take(5).toList(), allowMalformed: true), startsWith('%PDF'));
  });

  test('backup codec round-trips progress, banks, and settings', () async {
    final store = MemoryVocabStore();
    final controller = AppController(
      store: store,
      clock: () => DateTime.utc(2026, 12, 27, 9),
    );
    await store.init();
    await store.upsertBank(
      WordBank(
        id: 'custom',
        name: 'Custom Bank',
        source: 'import.csv',
        createdAt: DateTime.utc(2026, 12, 27),
      ),
      const [
        VocabWord(id: 'c0', english: 'apple', chinese: '苹果', bankId: 'custom'),
      ],
    );
    await store.saveState(
      const WordState(wordId: 'c0', mastery: WordMastery.learning, errorCount: 2),
    );
    await store.addStudyDuration(const Duration(minutes: 12));
    await store.recordReviewCheckin(DateTime.utc(2026, 12, 27));
    await store.setSpeechSettings(const SpeechSettings(rate: 0.8, autoPlayOnReveal: true));
    await store.setActiveBankId('custom');
    await controller.reload();

    final encoded = await controller.exportBackupJson();
    final decoded = const BackupCodec().decode(encoded);
    expect(decoded.banks.single.name, 'Custom Bank');
    expect(decoded.words.single.english, 'apple');
    expect(decoded.states.single.errorCount, 2);
    expect(decoded.speechSettings.autoPlayOnReveal, isTrue);
    expect(decoded.reviewCheckins, contains('2026-12-27'));

    final restored = MemoryVocabStore();
    await restored.restoreBackup(decoded);
    expect((await restored.listBanks()).single.name, 'Custom Bank');
    expect((await restored.wordsForBank('custom')).single.chinese, '苹果');
    expect((await restored.loadStates())['c0']!.errorCount, 2);
    expect((await restored.speechSettings()).rate, 0.8);
    expect(await restored.totalStudyDuration(), const Duration(minutes: 12));
  });

  test('backup decoder rejects invalid payloads', () {
    expect(
      () => const BackupCodec().decode('{"format":"other"}'),
      throwsFormatException,
    );
  });

  test('hard-word ranking and parent summary text', () {
    const builder = LearningReportBuilder();
    final words = [
      const VocabWord(id: 'a', english: 'apple', chinese: '苹果'),
      const VocabWord(id: 'b', english: 'river', chinese: '河流'),
      const VocabWord(id: 'c', english: 'window', chinese: '窗户'),
    ];
    final states = {
      'a': const WordState(wordId: 'a', mastery: WordMastery.learning, errorCount: 2),
      'b': const WordState(wordId: 'b', mastery: WordMastery.unfamiliar, errorCount: 5),
      'c': const WordState(wordId: 'c', mastery: WordMastery.mastered, errorCount: 0),
    };
    final hard = builder.topHardWords(words: words, states: states);
    expect(hard.map((entry) => entry.word.english), ['river', 'apple']);
    expect(hard.first.missCount, 5);

    final summary = builder.parentSummary(
      bankName: '小学核心基础（示例 84 词）',
      stats: const DashboardStats(
        totalWords: 84,
        learnedWords: 29,
        familiarCount: 6,
        masteredCount: 5,
        unfamiliarCount: 4,
        unlearnedCount: 55,
        learningCount: 19,
        studyDuration: Duration(minutes: 18),
        reviewStreak: 3,
        dueReviewCount: 4,
        mistakeCount: 4,
      ),
      hardWords: hard,
      accuracy: 0.75,
    );
    expect(summary, contains('学情反馈'));
    expect(summary, contains('小学核心基础'));
    expect(summary, contains('river'));
    expect(summary, contains('连续打卡：3 天'));
  });
}
