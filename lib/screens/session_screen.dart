import 'package:material_ui/material_ui.dart';

import '../core/shuttle.dart';
import '../core/shuffle_drill.dart';
import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../widgets/word_card.dart';
import 'shuffle_screen.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.controller,
    required this.speech,
    required this.groupIndex,
  });

  final AppController controller;
  final SpeechService speech;
  final int groupIndex;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final List<VocabWord> _studyWords;
  late final List<VocabWord> _sequence;
  int _index = 0;
  bool _listenPass = false;
  int _listenIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.beginSession();
    _studyWords = widget.controller.studyWordsForGroup(widget.groupIndex);
    _sequence = materializeShuttle(_studyWords);
  }

  @override
  void dispose() {
    widget.controller.endSession();
    super.dispose();
  }

  Future<void> _finishShuttle() async {
    for (final word in _studyWords) {
      await widget.controller.markLearned(word);
    }
    setState(() {
      _listenPass = true;
      _listenIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_studyWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Group ${widget.groupIndex + 1}')),
        body: const Center(
          child: Text('All words in this group are marked familiar.'),
        ),
      );
    }

    if (_listenPass) {
      return _buildListenRead(context);
    }

    final word = _sequence[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Group ${widget.groupIndex + 1} shuttle  ${_index + 1}/${_sequence.length}',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.controller.studyMode == StudyMode.tutor
                  ? 'Tutor mode: tap the card, learner recalls. 陪练模式'
                  : 'Self-study: follow the 3-tap card. 自学模式',
            ),
            const SizedBox(height: 16),
            ThreeTapWordCard(
              key: ValueKey('${word.id}-$_index'),
              word: word,
              mode: widget.controller.studyMode,
              onSpeak: () => widget.speech.speak(word),
            ),
            const Spacer(),
            Row(
              children: [
                OutlinedButton(
                  onPressed: _index == 0
                      ? null
                      : () => setState(() => _index -= 1),
                  child: const Text('Back'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    if (_index + 1 >= _sequence.length) {
                      await _finishShuttle();
                    } else {
                      setState(() => _index += 1);
                    }
                  },
                  child: Text(
                    _index + 1 >= _sequence.length ? 'Finish shuttle' : 'Next',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListenRead(BuildContext context) {
    final done = _listenIndex >= _studyWords.length;
    final word = done ? null : _studyWords[_listenIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('Listen & read  ·  听读')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tutor covers the screen. Learner repeats the English and says the Chinese. '
              '老师遮屏，学生跟读英文并说出中文。',
            ),
            const SizedBox(height: 24),
            if (!done && word != null)
              FilledButton.tonal(
                onPressed: () => widget.speech.speak(word),
                child: Text('Play ${word.english}'),
              ),
            const Spacer(),
            if (!done)
              FilledButton(
                onPressed: () => setState(() => _listenIndex += 1),
                child: const Text('Next word'),
              )
            else
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => ShuffleScreen(
                        controller: widget.controller,
                        speech: widget.speech,
                        scale: ShuffleScale.seven,
                        groupIndex: widget.groupIndex,
                        unitIndex: widget.groupIndex ~/ 4,
                      ),
                    ),
                  );
                },
                child: const Text('Start 7-word shuffle'),
              ),
          ],
        ),
      ),
    );
  }
}
