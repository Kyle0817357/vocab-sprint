import 'package:material_ui/material_ui.dart';

import '../core/shuffle_drill.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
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
      appBar: AppBar(title: const Text('Learn  ·  学习')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${structure.groups.length} groups · ${structure.units.length} units · ${structure.lessons.length} lessons',
          ),
          const SizedBox(height: 8),
          const Text('7 words / group, 28 / unit, 168 / lesson'),
          const SizedBox(height: 16),
          for (final unit in structure.units) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unit ${unit.index + 1}  ·  ${unit.words.length} words',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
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
                          child: const Text('Familiar filter 熟词筛选'),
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
                            child: Text('Group ${group.index + 1}'),
                          ),
                        OutlinedButton(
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
                          child: const Text('Word check 单词检查'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          Text('Progressive shuffle  ·  乱序混推',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scale in ShuffleScale.values)
                FilledButton(
                  onPressed: controller.words.length < scale.size &&
                          controller.words.isEmpty
                      ? null
                      : () {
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
                  child: Text('${scale.size}'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
