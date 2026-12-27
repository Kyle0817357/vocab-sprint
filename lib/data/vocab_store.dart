import 'models.dart';

abstract class VocabStore {
  Future<void> init();

  Future<List<WordBank>> listBanks();
  Future<WordBank?> getBank(String id);
  Future<void> upsertBank(WordBank bank, List<VocabWord> words);
  Future<void> deleteBank(String id);
  Future<List<VocabWord>> wordsForBank(String bankId);
  Future<List<VocabWord>> allWords();

  Future<String?> activeBankId();
  Future<void> setActiveBankId(String id);

  Future<StudyMode> studyMode();
  Future<void> setStudyMode(StudyMode mode);

  Future<Map<String, WordState>> loadStates();
  Future<void> saveState(WordState state);
  Future<void> saveStates(Iterable<WordState> states);

  Future<void> addStudyDuration(Duration duration);
  Future<Duration> totalStudyDuration();
  Future<void> setStudyDuration(Duration duration);

  Future<void> recordReviewCheckin(DateTime day);
  Future<Set<String>> reviewCheckinDays();
  Future<void> replaceReviewCheckins(Iterable<String> days);

  Future<SpeechSettings> speechSettings();
  Future<void> setSpeechSettings(SpeechSettings settings);

  Future<BackupSnapshot> exportBackup(DateTime now);
  Future<void> restoreBackup(BackupSnapshot snapshot);
}

String dayKey(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

int computeStreak(Set<String> days, DateTime today) {
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(dayKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  var streak = 0;
  while (days.contains(dayKey(cursor))) {
    streak += 1;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}
