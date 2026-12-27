import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../services/pdf_export.dart';
import '../state/app_controller.dart';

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
      setState(() => _status = dictation
          ? 'Dictation worksheet ready.'
          : 'Word strips ready.');
    } catch (error) {
      setState(() => _status = 'Export failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.controller.words.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Print  ·  打印')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Active bank: ${widget.controller.activeBank?.name ?? '-'}'),
          Text('$count words available'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : () => _export(dictation: false),
            icon: const Icon(Icons.content_cut),
            label: const Text('Export word strips  ·  纸条（英+中）'),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _export(dictation: true),
            icon: const Icon(Icons.edit_note),
            label: const Text('Export 84-word dictation  ·  默写纸'),
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (_status != null) Text(_status!),
          const SizedBox(height: 16),
          const Text(
            'Word strips print English and Chinese for cutting practice. '
            'The dictation sheet lists up to 84 English words with blank lines for Chinese meanings.',
          ),
        ],
      ),
    );
  }
}
