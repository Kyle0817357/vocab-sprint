import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import 'import_screen.dart';
import 'review_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.speech,
  });

  final AppController controller;
  final SpeechService speech;

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
  }

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocab Sprint'),
        actions: [
          IconButton(
            tooltip: 'Import word bank',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ImportScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            controller.activeBank?.name ?? 'No word bank',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Learned ${stats.learnedWords} / ${stats.totalWords}  ·  已学 / 总词数',
            key: const Key('dashboard-progress'),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: stats.totalWords == 0
                ? 0
                : stats.learnedWords / stats.totalWords,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(label: 'Familiar 熟词', value: '${stats.familiarCount}'),
              _StatChip(label: 'Mastered 掌握', value: '${stats.masteredCount}'),
              _StatChip(label: 'Unfamiliar 未掌握', value: '${stats.unfamiliarCount}'),
              _StatChip(label: 'Unlearned 未学', value: '${stats.unlearnedCount}'),
              _StatChip(
                label: 'Study time 时长',
                value: _formatDuration(stats.studyDuration),
              ),
              _StatChip(label: 'Streak 连续打卡', value: '${stats.reviewStreak}d'),
              _StatChip(label: 'Due 待复习', value: '${stats.dueReviewCount}'),
              _StatChip(label: 'Mistakes 错词', value: '${stats.mistakeCount}'),
            ],
          ),
          const SizedBox(height: 20),
          Text('Study mode  ·  学习模式', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<StudyMode>(
            segments: const [
              ButtonSegment(
                value: StudyMode.selfStudy,
                label: Text('Self-study'),
                icon: Icon(Icons.person_outline),
              ),
              ButtonSegment(
                value: StudyMode.tutor,
                label: Text('Tutor'),
                icon: Icon(Icons.school_outlined),
              ),
            ],
            selected: {controller.studyMode},
            onSelectionChanged: (value) => controller.setStudyMode(value.first),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: stats.dueReviewCount == 0
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReviewScreen(
                          controller: controller,
                          speech: speech,
                          standalone: true,
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.replay),
            label: Text('Review due words (${stats.dueReviewCount})'),
          ),
          const SizedBox(height: 12),
          if (controller.banks.length > 1) ...[
            Text('Word banks', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final bank in controller.banks)
              ListTile(
                title: Text(bank.name),
                subtitle: Text(bank.source),
                selected: bank.id == controller.activeBank?.id,
                onTap: () => controller.setActiveBank(bank.id),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label  $value'),
    );
  }
}
