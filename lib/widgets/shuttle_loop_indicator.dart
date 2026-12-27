import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';

class ShuttleLoopIndicator extends StatelessWidget {
  const ShuttleLoopIndicator({
    super.key,
    required this.words,
    required this.currentWordId,
    required this.stepIndex,
    required this.stepCount,
    this.compact = false,
  });

  final List<VocabWord> words;
  final String currentWordId;
  final int stepIndex;
  final int stepCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final progress = stepCount == 0 ? 0.0 : (stepIndex + 1) / stepCount;
    return Container(
      key: const Key('shuttle-loop'),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '折返跑进度',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(
                '第 ${stepIndex + 1} / $stepCount 步',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.slate,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.tealSoft,
            ),
          ),
          const SizedBox(height: 12),
          if (compact)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < words.length; i++)
                  _WordPill(
                    index: i + 1,
                    word: words[i],
                    active: words[i].id == currentWordId,
                  ),
              ],
            )
          else
            Column(
              children: [
                for (var i = 0; i < words.length; i++) ...[
                  _WordRow(
                    index: i + 1,
                    word: words[i],
                    active: words[i].id == currentWordId,
                    showConnector: i < words.length - 1,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _WordPill extends StatelessWidget {
  const _WordPill({
    required this.index,
    required this.word,
    required this.active,
  });

  final int index;
  final VocabWord word;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.teal : AppColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: active ? AppColors.teal : AppColors.line),
      ),
      child: Text(
        '$index  ${word.english}',
        style: TextStyle(
          color: active ? Colors.white : AppColors.ink,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.index,
    required this.word,
    required this.active,
    required this.showConnector,
  });

  final int index;
  final VocabWord word;
  final bool active;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.teal : AppColors.tealSoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$index',
                style: TextStyle(
                  color: active ? Colors.white : AppColors.tealDeep,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            if (showConnector)
              Container(
                width: 2,
                height: 16,
                color: AppColors.line,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: Text(
              word.english,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? AppColors.tealDeep : AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
