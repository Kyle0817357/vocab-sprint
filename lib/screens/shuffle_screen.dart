import 'package:material_ui/material_ui.dart';

import '../core/shuffle_drill.dart';
import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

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
  late ShuffleScale _scale;
  late List<VocabWord> _deck;
  int _index = 0;
  int _correct = 0;
  final List<VocabWord> _missed = [];
  bool _revealed = false;
  bool? _lastCorrect;

  @override
  void initState() {
    super.initState();
    widget.controller.beginSession();
    _scale = widget.scale;
    _reshuffle();
  }

  @override
  void dispose() {
    widget.controller.endSession();
    super.dispose();
  }

  void _reshuffle() {
    _deck = widget.controller.shuffleForScale(
      scale: _scale,
      groupIndex: widget.groupIndex,
      unitIndex: widget.unitIndex,
    );
    _index = 0;
    _correct = 0;
    _missed.clear();
    _revealed = false;
    _lastCorrect = null;
  }

  Future<void> _grade(bool correct) async {
    final word = _deck[_index];
    await widget.controller.recordShuffleOutcome(word: word, correct: correct);
    if (correct) {
      _correct += 1;
    } else {
      _missed.add(word);
    }
    setState(() {
      _lastCorrect = correct;
      _index += 1;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('乱序混推'),
        actions: [
          IconButton(
            tooltip: '重新洗牌',
            onPressed: () => setState(_reshuffle),
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              key: const Key('shuffle-scale-chips'),
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final scale in ShuffleScale.values)
                  ChoiceChip(
                    key: Key('shuffle-scale-${scale.size}'),
                    label: Text('${scale.size}'),
                    selected: _scale == scale,
                    onSelected: (_) {
                      setState(() {
                        _scale = scale;
                        _reshuffle();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_deck.isEmpty)
              const Expanded(
                child: Center(child: Text('这一档暂时没有可练的单词。')),
              )
            else if (_index >= _deck.length)
              Expanded(child: _summary(context))
            else
              Expanded(child: _card(context)),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final word = _deck[_index];
    final asked = _index;
    final accuracy = asked == 0 ? 0.0 : _correct / asked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '第 ${_index + 1} / ${_deck.length} 词',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Text(
              asked == 0
                  ? '正确率 --'
                  : '正确率 ${(accuracy * 100).toStringAsFixed(0)}%',
              key: const Key('shuffle-live-accuracy'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.tealDeep,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  word.english,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (word.phonetic != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    word.phonetic!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.tealSoft,
                        ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  _revealed ? word.chinese : '先回忆中文意思',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _revealed ? Colors.white : const Color(0xFFB7C7C1),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (_lastCorrect != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _lastCorrect! ? '上一词正确' : '上一词未掌握',
                    style: TextStyle(
                      color: _lastCorrect! ? AppColors.tealSoft : AppColors.amberSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => widget.speech.speak(word),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('发音'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _revealed = true),
                child: const Text('显示释义'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _grade(false),
                child: const Text('未掌握'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _grade(true),
                child: const Text('掌握'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final asked = _deck.length;
    final accuracy = asked == 0 ? 0.0 : _correct / asked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Text(
                '正确率 ${(accuracy * 100).toStringAsFixed(0)}%',
                key: const Key('shuffle-accuracy'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text('$_correct / $asked  ·  错词 ${_missed.length}'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _missed.isEmpty
              ? const Center(child: Text('这一轮没有错词。'))
              : ListView.separated(
                  itemCount: _missed.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final word = _missed[index];
                    return ListTile(
                      tileColor: AppColors.coralSoft,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      title: Text(word.english),
                      subtitle: Text(word.chinese),
                    );
                  },
                ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('完成'),
        ),
      ],
    );
  }
}
