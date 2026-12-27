import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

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

  String _nextIntervalLabel(WordState state, {required bool correct}) {
    if (!correct) return ReviewIntervals.labels.first;
    final nextStage = state.srsStage + 1;
    if (nextStage >= ReviewIntervals.labels.length) {
      return '已掌握';
    }
    return ReviewIntervals.labels[nextStage];
  }

  @override
  Widget build(BuildContext context) {
    final body = _queue.isEmpty
        ? const Center(
            child: Text('暂无待复习单词。完成一组学习后，间隔复习会出现在这里。'),
          )
        : _index >= _queue.length
            ? Center(
                child: FilledButton(
                  onPressed: () {
                    setState(_reloadQueue);
                  },
                  child: const Text('本轮复习完成 · 刷新队列'),
                ),
              )
            : _reviewCard(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('间隔复习'),
        automaticallyImplyLeading: widget.standalone,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: body,
      ),
    );
  }

  Widget _reviewCard(BuildContext context) {
    final word = _queue[_index];
    final state = widget.controller.stateOf(word.id);
    final current = state.srsStage.clamp(0, ReviewIntervals.labels.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '待复习 ${_index + 1} / ${_queue.length}  ·  先回忆，再核对',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.slate,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < ReviewIntervals.labels.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: i == current ? AppColors.teal : AppColors.card,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: i == current ? AppColors.teal : AppColors.line,
                  ),
                ),
                child: Text(
                  ReviewIntervals.labels[i],
                  style: TextStyle(
                    color: i == current ? Colors.white : AppColors.slate,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  key: const Key('review-speak'),
                  tooltip: '播放发音',
                  iconSize: 36,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(72, 72),
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => widget.speech.speak(word),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
                const SizedBox(height: 20),
                Text(
                  word.english,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (word.phonetic != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    word.phonetic!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.teal,
                        ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  _revealed ? word.chinese : '先说出中文意思',
                  key: Key(_revealed ? 'review-meaning-visible' : 'review-meaning-hidden'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _revealed ? AppColors.ink : AppColors.slate,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async {
            setState(() => _revealed = true);
            if (widget.controller.speechSettings.autoPlayOnReveal) {
              await widget.speech.speak(word);
            }
          },
          child: Text(_revealed ? '已显示答案' : '显示答案'),
        ),
        const SizedBox(height: 8),
        Text(
          '记住：下一轮 ${_nextIntervalLabel(state, correct: true)}  ·  未记住：${_nextIntervalLabel(state, correct: false)}',
          key: const Key('review-next-interval'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.tealDeep,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _grade(false),
                child: const Text('未记住'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _grade(true),
                child: const Text('记住了'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
