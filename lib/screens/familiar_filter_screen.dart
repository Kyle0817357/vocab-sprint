import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/sticky_action_bar.dart';

class FamiliarFilterScreen extends StatefulWidget {
  const FamiliarFilterScreen({
    super.key,
    required this.controller,
    required this.unitIndex,
  });

  final AppController controller;
  final int unitIndex;

  @override
  State<FamiliarFilterScreen> createState() => _FamiliarFilterScreenState();
}

class _FamiliarFilterScreenState extends State<FamiliarFilterScreen> {
  final Set<String> _revealed = {};

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.controller.unitWords(widget.unitIndex);
    final selected = words
        .where((word) => widget.controller.stateOf(word.id).isFamiliar)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text('第 ${widget.unitIndex + 1} 单元 · 熟词筛选'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              '点单词查看中文。能快速读出并说出意思的，点右侧小灯泡标为熟词。',
              key: const Key('familiar-filter-hint'),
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
                final familiar = widget.controller.stateOf(word.id).isFamiliar;
                final revealed = _revealed.contains(word.id);
                return Material(
                  color: familiar ? AppColors.amberSoft : AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    key: Key('familiar-row-${word.english}'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        if (revealed) {
                          _revealed.remove(word.id);
                        } else {
                          _revealed.add(word.id);
                        }
                      });
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: familiar ? AppColors.amber : AppColors.line,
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
                                const SizedBox(height: 2),
                                Text(
                                  revealed
                                      ? word.chinese
                                      : (word.phonetic ?? '点击查看释义'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: revealed
                                            ? AppColors.tealDeep
                                            : AppColors.slate,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: Key('familiar-${word.english}'),
                            tooltip: familiar ? '取消熟词' : '标为熟词',
                            onPressed: () => widget.controller
                                .setFamiliar(word.id, !familiar),
                            icon: Icon(
                              familiar
                                  ? Icons.lightbulb
                                  : Icons.lightbulb_outline,
                              color: familiar
                                  ? AppColors.amber
                                  : AppColors.slate,
                            ),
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
              '已选熟词  $selected / ${words.length}',
              key: const Key('familiar-selected-count'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            actionLabel: '提交',
            actionKey: const Key('familiar-submit'),
            onAction: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
