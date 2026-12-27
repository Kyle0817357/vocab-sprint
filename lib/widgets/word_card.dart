import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

enum CardTapStage { prompt, spoken, meaning, recall }

class ThreeTapWordCard extends StatefulWidget {
  const ThreeTapWordCard({
    super.key,
    required this.word,
    required this.onSpeak,
    this.mode = StudyMode.selfStudy,
    this.onStageChanged,
  });

  final VocabWord word;
  final Future<void> Function() onSpeak;
  final StudyMode mode;
  final ValueChanged<CardTapStage>? onStageChanged;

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
            ? 'Tap 1 · Play pronunciation  ·  第1击发音'
            : 'Tap to hear the word  ·  点击听发音';
      case CardTapStage.spoken:
        return 'Tap 2 · Show Chinese meaning  ·  第2击显示中文';
      case CardTapStage.meaning:
        return 'Tap 3 · Hide meaning and recall  ·  第3击隐义回忆';
      case CardTapStage.recall:
        return 'Meaning hidden · recall, then tap to hear again  ·  隐义回忆';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showMeaning = stage == CardTapStage.meaning;
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: const Key('three-tap-card'),
        borderRadius: BorderRadius.circular(24),
        onTap: handleTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.word.english,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.word.phonetic != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.word.phonetic!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: showMeaning ? 1 : 0,
                child: Text(
                  showMeaning ? widget.word.chinese : '••••',
                  key: Key(showMeaning ? 'meaning-visible' : 'meaning-hidden'),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
