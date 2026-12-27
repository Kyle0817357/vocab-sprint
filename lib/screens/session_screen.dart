import 'package:material_ui/material_ui.dart';

import '../core/shuffle_drill.dart';
import '../core/shuttle.dart';
import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/session_summary_dialog.dart';
import '../widgets/shuttle_loop_indicator.dart';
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
  late final DateTime _startedAt;
  int _index = 0;
  bool _listenPass = false;
  int _listenIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.beginSession();
    _startedAt = widget.controller.clock();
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

  Future<void> _showSummaryThenShuffle() async {
    final elapsed = widget.controller.clock().difference(_startedAt);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return SessionSummaryDialog(
          wordsLearned: _studyWords.length,
          duration: elapsed.isNegative ? Duration.zero : elapsed,
          onContinue: () {
            Navigator.of(dialogContext).pop();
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_studyWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('第 ${widget.groupIndex + 1} 组')),
        body: const Center(
          child: Text('本组单词都已标为熟词。'),
        ),
      );
    }

    if (_listenPass) {
      return _buildListenRead(context);
    }

    final word = _sequence[_index];
    final compact = AppBreakpoints.isCompact(context);
    final indicator = ShuttleLoopIndicator(
      words: _studyWords,
      currentWordId: word.id,
      stepIndex: _index,
      stepCount: _sequence.length,
      compact: compact,
    );
    final card = ThreeTapWordCard(
      key: ValueKey('${word.id}-$_index'),
      word: word,
      mode: widget.controller.studyMode,
      autoPlayOnReveal: widget.controller.speechSettings.autoPlayOnReveal,
      onSpeak: () => widget.speech.speak(word),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('第 ${widget.groupIndex + 1} 组 · 折返跑'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Text(
              widget.controller.studyMode == StudyMode.tutor
                  ? '陪练模式：点卡片，让学生回忆。'
                  : '自学模式：按三击卡片完成发音、释义和回忆。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.slate,
                  ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: compact
                  ? ListView(
                      children: [
                        indicator,
                        const SizedBox(height: 12),
                        card,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 240,
                          child: SingleChildScrollView(child: indicator),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: card,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton(
                  onPressed:
                      _index == 0 ? null : () => setState(() => _index -= 1),
                  child: const Text('上一步'),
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
                    _index + 1 >= _sequence.length ? '完成折返跑' : '下一步',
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
      appBar: AppBar(title: const Text('听读练习')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '老师遮屏。学生跟读英文并说出中文。',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.slate,
                  ),
            ),
            const SizedBox(height: 24),
            if (!done && word != null) ...[
              Text(
                '${_listenIndex + 1} / ${_studyWords.length}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.slate,
                    ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => widget.speech.speak(word),
                icon: const Icon(Icons.volume_up_rounded),
                label: Text('播放  ${word.english}'),
              ),
            ],
            const Spacer(),
            if (!done)
              FilledButton(
                onPressed: () => setState(() => _listenIndex += 1),
                child: const Text('下一个'),
              )
            else
              FilledButton(
                onPressed: _showSummaryThenShuffle,
                child: const Text('查看本组汇总'),
              ),
          ],
        ),
      ),
    );
  }
}
