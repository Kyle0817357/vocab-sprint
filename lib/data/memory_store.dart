import 'models.dart';
import 'vocab_store.dart';

class MemoryVocabStore implements VocabStore {
  final Map<String, WordBank> _banks = {};
  final Map<String, List<VocabWord>> _words = {};
  final Map<String, WordState> _states = {};
  String? _activeBankId;
  StudyMode _mode = StudyMode.selfStudy;
  Duration _studyDuration = Duration.zero;
  final Set<String> _checkins = {};
  SpeechSettings _speech = const SpeechSettings();

  @override
  Future<void> init() async {}

  @override
  Future<List<WordBank>> listBanks() async => _banks.values.toList();

  @override
  Future<WordBank?> getBank(String id) async => _banks[id];

  @override
  Future<void> upsertBank(WordBank bank, List<VocabWord> words) async {
    _banks[bank.id] = bank;
    _words[bank.id] = [
      for (var i = 0; i < words.length; i++)
        words[i].copyWith(bankId: bank.id, order: i),
    ];
    _activeBankId ??= bank.id;
  }

  @override
  Future<void> deleteBank(String id) async {
    final removed = _words.remove(id) ?? const <VocabWord>[];
    _banks.remove(id);
    for (final word in removed) {
      _states.remove(word.id);
    }
    if (_activeBankId == id) {
      _activeBankId = _banks.keys.isEmpty ? null : _banks.keys.first;
    }
  }

  @override
  Future<List<VocabWord>> wordsForBank(String bankId) async =>
      List<VocabWord>.from(_words[bankId] ?? const []);

  @override
  Future<List<VocabWord>> allWords() async => [
        for (final words in _words.values) ...words,
      ];

  @override
  Future<String?> activeBankId() async => _activeBankId;

  @override
  Future<void> setActiveBankId(String id) async {
    _activeBankId = id;
  }

  @override
  Future<StudyMode> studyMode() async => _mode;

  @override
  Future<void> setStudyMode(StudyMode mode) async {
    _mode = mode;
  }

  @override
  Future<Map<String, WordState>> loadStates() async =>
      Map<String, WordState>.from(_states);

  @override
  Future<void> saveState(WordState state) async {
    _states[state.wordId] = state;
  }

  @override
  Future<void> saveStates(Iterable<WordState> states) async {
    for (final state in states) {
      _states[state.wordId] = state;
    }
  }

  @override
  Future<void> addStudyDuration(Duration duration) async {
    _studyDuration += duration;
  }

  @override
  Future<Duration> totalStudyDuration() async => _studyDuration;

  @override
  Future<void> setStudyDuration(Duration duration) async {
    _studyDuration = duration;
  }

  @override
  Future<void> recordReviewCheckin(DateTime day) async {
    _checkins.add(dayKey(day));
  }

  @override
  Future<Set<String>> reviewCheckinDays() async => Set<String>.from(_checkins);

  @override
  Future<void> replaceReviewCheckins(Iterable<String> days) async {
    _checkins
      ..clear()
      ..addAll(days);
  }

  @override
  Future<SpeechSettings> speechSettings() async => _speech;

  @override
  Future<void> setSpeechSettings(SpeechSettings settings) async {
    _speech = settings;
  }

  @override
  Future<BackupSnapshot> exportBackup(DateTime now) async {
    return BackupSnapshot(
      exportedAt: now,
      activeBankId: _activeBankId,
      studyMode: _mode,
      studyDuration: _studyDuration,
      speechSettings: _speech,
      reviewCheckins: _checkins.toList()..sort(),
      banks: _banks.values.toList(),
      words: await allWords(),
      states: _states.values.toList(),
    );
  }

  @override
  Future<void> restoreBackup(BackupSnapshot snapshot) async {
    _banks
      ..clear()
      ..addEntries([for (final bank in snapshot.banks) MapEntry(bank.id, bank)]);
    _words.clear();
    for (final word in snapshot.words) {
      _words.putIfAbsent(word.bankId, () => []).add(word);
    }
    for (final entry in _words.entries) {
      entry.value.sort((a, b) => a.order.compareTo(b.order));
    }
    _states
      ..clear()
      ..addEntries([
        for (final state in snapshot.states) MapEntry(state.wordId, state),
      ]);
    _activeBankId = snapshot.activeBankId ??
        (_banks.keys.isEmpty ? null : _banks.keys.first);
    _mode = snapshot.studyMode;
    _studyDuration = snapshot.studyDuration;
    _speech = snapshot.speechSettings;
    _checkins
      ..clear()
      ..addAll(snapshot.reviewCheckins);
  }
}
