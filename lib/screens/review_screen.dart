import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../widgets/word_card.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.controller,
    required this.speech,
    this.standalone = false,
  });

  final AppController controller;
  final SpeechService speech;
  final bool standalone;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<VocabWord> _queue;
  int _index = 0;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
    widget.controller.beginSession();
    _reloadQueue();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    widget.controller.endSession();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _reloadQueue() {
    final due = widget.controller.dueReviewWords();
    final mistakes = widget.controller.mistakeQueue();
    final seen = <String>{};
    _queue = [
      for (final word in [...due, ...mistakes])
        if (seen.add(word.id)) word,
    ];
    _index = 0;
    _revealed = false;
  }

  Future<void> _grade(bool correct) async {
    final word = _queue[_index];
    await widget.controller.completeReview(word: word, correct: correct);
    setState(() {
      _index += 1;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = _queue.isEmpty
        ? const Center(
            child: Text('No reviews due. 暂无待复习单词。'),
          )
        : _index >= _queue.length
            ? Center(
                child: FilledButton(
                  onPressed: () {
                    setState(_reloadQueue);
                  },
                  child: const Text('Review complete · Refresh queue'),
                ),
              )
            : _reviewCard(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spaced review  ·  抗遗忘复习'),
        automaticallyImplyLeading: widget.standalone,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: body,
      ),
    );
  }

  Widget _reviewCard(BuildContext context) {
    final word = _queue[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Due ${_index + 1} / ${_queue.length}  ·  follow → recall → answer'),
        const SizedBox(height: 12),
        ThreeTapWordCard(
          key: ValueKey(word.id),
          word: word,
          mode: widget.controller.studyMode,
          onSpeak: () => widget.speech.speak(word),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() => _revealed = true),
          child: Text(_revealed ? word.chinese : 'Show answer'),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _grade(false),
                child: const Text('Miss'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _grade(true),
                child: const Text('Remembered'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
