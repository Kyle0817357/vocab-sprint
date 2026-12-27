import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';

enum CardTapStage { prompt, spoken, meaning, recall }

class ThreeTapWordCard extends StatefulWidget {
  const ThreeTapWordCard({
    super.key,
    required this.word,
    required this.onSpeak,
    this.mode = StudyMode.selfStudy,
    this.onStageChanged,
    this.autoPlayOnReveal = false,
  });

  final VocabWord word;
  final Future<void> Function() onSpeak;
  final StudyMode mode;
  final ValueChanged<CardTapStage>? onStageChanged;
  final bool autoPlayOnReveal;

  @override
  State<ThreeTapWordCard> createState() => ThreeTapWordCardState();
}

class ThreeTapWordCardState extends State<ThreeTapWordCard> {
  CardTapStage stage = CardTapStage.prompt;

  @override
  void didUpdateWidget(covariant ThreeTapWordCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      stage = CardTapStage.prompt;
    }
  }

  Future<void> handleTap() async {
    switch (stage) {
      case CardTapStage.prompt:
        await widget.onSpeak();
        setState(() => stage = CardTapStage.spoken);
      case CardTapStage.spoken:
        setState(() => stage = CardTapStage.meaning);
        if (widget.autoPlayOnReveal) {
          await widget.onSpeak();
        }
      case CardTapStage.meaning:
        setState(() => stage = CardTapStage.recall);
      case CardTapStage.recall:
        await widget.onSpeak();
        setState(() => stage = CardTapStage.spoken);
    }
    widget.onStageChanged?.call(stage);
  }

  String get hint {
    switch (stage) {
      case CardTapStage.prompt:
        return widget.mode == StudyMode.tutor
            ? '第 1 击 · 播放发音'
            : '点击听发音';
      case CardTapStage.spoken:
        return '第 2 击 · 显示中文';
      case CardTapStage.meaning:
        return '第 3 击 · 隐藏释义并回忆';
      case CardTapStage.recall:
        return '释义已隐藏 · 先回忆，再点击重听';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showMeaning = stage == CardTapStage.meaning;
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        key: const Key('three-tap-card'),
        borderRadius: BorderRadius.circular(28),
        onTap: handleTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.line),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF3FAF7)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton.filledTonal(
                  tooltip: '播放发音',
                  onPressed: () => widget.onSpeak(),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ),
              Text(
                widget.word.english,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              if (widget.word.phonetic != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.word.phonetic!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: showMeaning ? 1 : 0.35,
                child: Text(
                  showMeaning ? widget.word.chinese : '••••',
                  key: Key(showMeaning ? 'meaning-visible' : 'meaning-hidden'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: showMeaning ? AppColors.ink : AppColors.slate,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.tealDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
