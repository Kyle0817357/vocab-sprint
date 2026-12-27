import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/sticky_action_bar.dart';

class WordCheckScreen extends StatefulWidget {
  const WordCheckScreen({
    super.key,
    required this.controller,
    required this.unitIndex,
  });

  final AppController controller;
  final int unitIndex;

  @override
  State<WordCheckScreen> createState() => _WordCheckScreenState();
}

class _WordCheckScreenState extends State<WordCheckScreen> {
  final Set<String> _unmastered = {};

  @override
  Widget build(BuildContext context) {
    final words = widget.controller.unitWords(widget.unitIndex);
    return Scaffold(
      appBar: AppBar(
        title: Text('第 ${widget.unitIndex + 1} 单元 · 单词检查'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              '勾选尚未掌握的单词。提交后它们会进入优先复习队列。',
              key: const Key('word-check-hint'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.slate,
                  ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: words.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final word = words[index];
                final checked = _unmastered.contains(word.id);
                return Material(
                  color: checked ? AppColors.coralSoft : AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        if (checked) {
                          _unmastered.remove(word.id);
                        } else {
                          _unmastered.add(word.id);
                        }
                      });
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: checked ? AppColors.coral : AppColors.line,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  word.english,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  word.chinese,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: AppColors.slate),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            key: Key('check-${word.english}'),
                            value: checked,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  _unmastered.add(word.id);
                                } else {
                                  _unmastered.remove(word.id);
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          StickyActionBar(
            leading: Text(
              '已选: ${_unmastered.length}',
              key: const Key('word-check-count'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            actionLabel: '提交',
            actionKey: const Key('word-check-submit'),
            onAction: () async {
              await widget.controller.submitUnitCheck(
                unitIndex: widget.unitIndex,
                unmasteredIds: _unmastered,
              );
              if (context.mounted && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
