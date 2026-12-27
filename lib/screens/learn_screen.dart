import 'package:material_ui/material_ui.dart';

import '../core/shuffle_drill.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'familiar_filter_screen.dart';
import 'session_screen.dart';
import 'shuffle_screen.dart';
import 'word_check_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({
    super.key,
    required this.controller,
    required this.speech,
  });

  final AppController controller;
  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    final structure = controller.structure;
    return Scaffold(
      appBar: AppBar(title: const Text('学习路径')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              '${structure.groups.length} 组 · ${structure.units.length} 单元 · ${structure.lessons.length} 课\n每组 7 词，每单元 28 词，每课 168 词',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SizedBox(height: 16),
          for (final unit in structure.units) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '第 ${unit.index + 1} 单元  ·  ${unit.words.length} 词',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FamiliarFilterScreen(
                                  controller: controller,
                                  unitIndex: unit.index,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.lightbulb_outline, size: 18),
                          label: const Text('熟词筛选'),
                        ),
                        for (final group in unit.groups)
                          FilledButton.tonal(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SessionScreen(
                                    controller: controller,
                                    speech: speech,
                                    groupIndex: group.index,
                                  ),
                                ),
                              );
                            },
                            child: Text('第 ${group.index + 1} 组'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WordCheckScreen(
                                  controller: controller,
                                  unitIndex: unit.index,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.fact_check_outlined, size: 18),
                          label: const Text('单词检查'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Text(
            '乱序混推',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scale in ShuffleScale.values)
                FilterChip(
                  label: Text('${scale.size} 词'),
                  selected: false,
                  onSelected: controller.words.isEmpty
                      ? null
                      : (_) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ShuffleScreen(
                                controller: controller,
                                speech: speech,
                                scale: scale,
                                groupIndex: 0,
                                unitIndex: 0,
                              ),
                            ),
                          );
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
