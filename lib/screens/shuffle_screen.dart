import 'package:material_ui/material_ui.dart';

import '../core/shuffle_drill.dart';
import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';

class ShuffleScreen extends StatefulWidget {
  const ShuffleScreen({
    super.key,
    required this.controller,
    required this.speech,
    required this.scale,
    required this.groupIndex,
    required this.unitIndex,
  });

  final AppController controller;
  final SpeechService speech;
  final ShuffleScale scale;
  final int groupIndex;
  final int unitIndex;

  @override
  State<ShuffleScreen> createState() => _ShuffleScreenState();
}

class _ShuffleScreenState extends State<ShuffleScreen> {
  late List<VocabWord> _deck;
  int _index = 0;
  int _correct = 0;
  final List<String> _missed = [];
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    widget.controller.beginSession();
    _reshuffle();
  }

  @override
  void dispose() {
    widget.controller.endSession();
    super.dispose();
  }

  void _reshuffle() {
    _deck = widget.controller.shuffleForScale(
      scale: widget.scale,
      groupIndex: widget.groupIndex,
      unitIndex: widget.unitIndex,
    );
    _index = 0;
    _correct = 0;
    _missed.clear();
    _revealed = false;
  }

  Future<void> _grade(bool correct) async {
    final word = _deck[_index];
    await widget.controller.recordShuffleOutcome(word: word, correct: correct);
    if (correct) {
      _correct += 1;
    } else {
      _missed.add(word.id);
    }
    setState(() {
      _index += 1;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_deck.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.scale.size}-word shuffle')),
        body: const Center(child: Text('No words available for this shuffle.')),
      );
    }

    final finished = _index >= _deck.length;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.scale.size}-word shuffle  ·  乱序混推'),
        actions: [
          IconButton(
            tooltip: 'Shuffle again',
            onPressed: () => setState(_reshuffle),
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: finished ? _summary(context) : _card(context),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final word = _deck[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Word ${_index + 1} / ${_deck.length}'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  word.english,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 12),
                Text(_revealed ? word.chinese : 'Recall the meaning'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => widget.speech.speak(word),
          child: const Text('Play pronunciation'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => setState(() => _revealed = true),
          child: const Text('Reveal meaning'),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _grade(false),
                child: const Text('Miss  未掌握'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _grade(true),
                child: const Text('Correct  掌握'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final asked = _deck.length;
    final accuracy = asked == 0 ? 0 : _correct / asked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Accuracy ${(accuracy * 100).toStringAsFixed(0)}%  ·  $_correct / $asked',
          key: const Key('shuffle-accuracy'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text('Misses: ${_missed.length}'),
        const Spacer(),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
