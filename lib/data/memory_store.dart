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
  Future<List<VocabWord>> wordsForBank(String bankId) async =>
      List<VocabWord>.from(_words[bankId] ?? const []);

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
  Future<void> recordReviewCheckin(DateTime day) async {
    _checkins.add(dayKey(day));
  }

  @override
  Future<Set<String>> reviewCheckinDays() async => Set<String>.from(_checkins);
}
