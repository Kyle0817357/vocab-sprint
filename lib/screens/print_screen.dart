import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../services/pdf_export.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class PrintScreen extends StatefulWidget {
  const PrintScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends State<PrintScreen> {
  final _pdf = PdfExportService();
  bool _busy = false;
  String? _status;
  String _scope = 'lesson';
  int _unitIndex = 0;
  String _mode = 'dictation';
  DictationDirection _direction = DictationDirection.englishToChinese;
  bool _includeAnswerKey = true;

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

  String get _scopeLabel {
    switch (_scope) {
      case 'unit':
        return '第 ${_unitIndex + 1} 单元 · 28 词';
      case 'mistakes':
        return '当前错词 / 复习清单';
      default:
        return '整课最多 84 词';
    }
  }

  String get _modeLabel =>
      _mode == 'dictation' ? '84 词默写纸 + 答案页' : '7 词抗遗忘条';

  Future<void> _export() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final words = widget.controller.printScopeWords(
        scope: _scope,
        unitIndex: _unitIndex,
      );
      if (words.isEmpty) {
        setState(() => _status = '当前范围没有可打印的单词。');
        return;
      }
      final title = widget.controller.activeBank?.name ?? 'Vocab Sprint';
      final bytes = _mode == 'dictation'
          ? await _pdf.buildDictationSheet(
              words,
              title: '$title · 默写纸',
              direction: _direction,
              date: widget.controller.clock(),
              includeAnswerKey: _includeAnswerKey,
            )
          : await _pdf.buildAntiForgettingStrips(
              words,
              title: '$title · 抗遗忘条',
            );
      await Printing.layoutPdf(onLayout: (_) async => bytes);
      setState(() => _status = '已生成 $_modeLabel，共 ${words.length} 词。');
    } catch (error) {
      setState(() => _status = '导出失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.controller.printScopeWords(
      scope: _scope,
      unitIndex: _unitIndex,
    );
    final units = widget.controller.structure.units;
    return Scaffold(
      appBar: AppBar(title: const Text('打印中心')),
      body: ListView(
        key: const Key('print-center'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '词库',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const Key('print-bank-switcher'),
                  initialValue: widget.controller.activeBank?.id,
                  isExpanded: true,
                  items: [
                    for (final bank in widget.controller.banks)
                      DropdownMenuItem(
                        value: bank.id,
                        child: Text(bank.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null) widget.controller.setActiveBank(id);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '打印范围',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('整课 84 词'),
                selected: _scope == 'lesson',
                onSelected: (_) => setState(() => _scope = 'lesson'),
              ),
              ChoiceChip(
                label: const Text('指定单元'),
                selected: _scope == 'unit',
                onSelected: (_) => setState(() => _scope = 'unit'),
              ),
              ChoiceChip(
                label: const Text('错词 / 复习清单'),
                selected: _scope == 'mistakes',
                onSelected: (_) => setState(() => _scope = 'mistakes'),
              ),
            ],
          ),
          if (_scope == 'unit') ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final unit in units)
                  ChoiceChip(
                    label: Text('第 ${unit.index + 1} 单元'),
                    selected: _unitIndex == unit.index,
                    onSelected: (_) => setState(() => _unitIndex = unit.index),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            '打印模式',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                key: const Key('print-mode-dictation'),
                label: const Text('默写纸 + 答案'),
                selected: _mode == 'dictation',
                onSelected: (_) => setState(() => _mode = 'dictation'),
              ),
              ChoiceChip(
                key: const Key('print-mode-strips'),
                label: const Text('7 词抗遗忘条'),
                selected: _mode == 'strips',
                onSelected: (_) => setState(() => _mode = 'strips'),
              ),
            ],
          ),
          if (_mode == 'dictation') ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('英译汉'),
                  selected: _direction == DictationDirection.englishToChinese,
                  onSelected: (_) => setState(
                    () => _direction = DictationDirection.englishToChinese,
                  ),
                ),
                ChoiceChip(
                  label: const Text('汉译英'),
                  selected: _direction == DictationDirection.chineseToEnglish,
                  onSelected: (_) => setState(
                    () => _direction = DictationDirection.chineseToEnglish,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Expanded(child: Text('附参考答案页')),
                Switch(
                  value: _includeAnswerKey,
                  onChanged: (value) => setState(() => _includeAnswerKey = value),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Container(
            key: const Key('print-preview-card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.tealSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '即将生成',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.tealDeep,
                      ),
                ),
                const SizedBox(height: 8),
                Text('词库：${widget.controller.activeBank?.name ?? '未选择'}'),
                Text('范围：$_scopeLabel'),
                Text('模式：$_modeLabel'),
                Text('词数：${words.length}'),
                if (_mode == 'dictation')
                  Text(
                    _direction == DictationDirection.englishToChinese
                        ? '方向：英译汉  ·  双栏 A4  ·  含姓名栏与得分框'
                        : '方向：汉译英  ·  双栏 A4  ·  含姓名栏与得分框',
                  )
                else
                  const Text('每组 7 词，含音标、中文和 5m–15d 复习勾选框'),
                if (words.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '示例：${words.take(3).map((word) => word.english).join('、')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('print-export'),
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.print),
            label: const Text('一键导出 / 保存'),
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (_status != null) Text(_status!),
        ],
      ),
    );
  }
}
