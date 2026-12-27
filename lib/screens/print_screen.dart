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

  Future<void> _export({required bool dictation}) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final words = widget.controller.words;
      final bytes = dictation
          ? await _pdf.buildDictationSheet(
              words.take(84).toList(),
              title: 'Vocab Sprint dictation · 默写纸',
            )
          : await _pdf.buildWordStrips(
              words,
              title: 'Vocab Sprint word strips · 单词纸条',
            );
      await Printing.layoutPdf(onLayout: (_) async => bytes);
      setState(() => _status = dictation ? '默写纸已准备好。' : '单词纸条已准备好。');
    } catch (error) {
      setState(() => _status = '导出失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.controller.words.length;
    return Scaffold(
      appBar: AppBar(title: const Text('打印')),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.controller.activeBank?.name ?? '未选择词库',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text('$count 个单词可用于打印'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : () => _export(dictation: false),
            icon: const Icon(Icons.content_cut),
            label: const Text('导出单词纸条（英+中）'),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _export(dictation: true),
            icon: const Icon(Icons.edit_note),
            label: const Text('导出 84 词默写纸'),
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (_status != null) Text(_status!),
          const SizedBox(height: 16),
          Text(
            '纸条同时打印英文和中文，方便剪开练习。默写纸列出最多 84 个英文单词，并留下中文填写空行。',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.slate,
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}
