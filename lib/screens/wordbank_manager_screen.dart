import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services/local_files.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class WordbankManagerScreen extends StatefulWidget {
  const WordbankManagerScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<WordbankManagerScreen> createState() => _WordbankManagerScreenState();
}

class _WordbankManagerScreenState extends State<WordbankManagerScreen> {
  final _files = const LocalFiles();
  final _nameController = TextEditingController();
  ImportedBank? _preview;
  String? _filename;
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _nameController.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _downloadTemplate() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final path = await _files.saveText(
        filename: 'vocab_sprint_template.csv',
        content: widget.controller.csvTemplate(),
        allowedExtensions: const ['csv'],
      );
      setState(() {
        _message = path == null ? '已取消保存模板。' : '模板已保存：$path';
      });
    } catch (error) {
      setState(() => _message = '保存模板失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _message = null;
      _preview = null;
    });
    try {
      final picked = await _files.pickText();
      if (picked == null) {
        setState(() => _busy = false);
        return;
      }
      final preview = widget.controller.previewImport(
        content: picked.content,
        filename: picked.name,
      );
      _nameController.text = preview.name;
      setState(() {
        _filename = picked.name;
        _preview = preview;
        _message = preview.words.isEmpty
            ? preview.issues.map((issue) => issue.message).join('\n')
            : null;
      });
    } catch (error) {
      setState(() => _message = '读取文件失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmImport() async {
    final preview = _preview;
    if (preview == null || preview.words.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.controller.confirmImport(
        preview,
        bankName: _nameController.text,
      );
      setState(() {
        _message = '已导入 ${preview.words.length} 词到 ${_nameController.text.trim()}。';
        _preview = null;
      });
    } catch (error) {
      setState(() => _message = '导入失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(WordBank bank) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除自定义词库'),
        content: Text('确定删除「${bank.name}」？此操作不能撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteCustomBank(bank.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isCompact(context);
    return Scaffold(
      appBar: AppBar(title: const Text('词库管理与导入')),
      body: ListView(
        key: const Key('wordbank-manager'),
        padding: EdgeInsets.fromLTRB(16, 8, 16, compact ? 16 : 32),
        children: [
          Text(
            '内置与自定义词库',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          for (final overview in widget.controller.bankOverviews) ...[
            _BankTile(
              overview: overview,
              active: overview.bank.id == widget.controller.activeBank?.id,
              onSelect: () => widget.controller.setActiveBank(overview.bank.id),
              onDelete: overview.bank.isBundled ? null : () => _delete(overview.bank),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
          Text(
            'Excel 友好导入',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line),
            ),
            child: const Text(
              '模板列：word, phonetic, meaning, unit, group\n'
              '支持 CSV / TSV / JSON。导入前会预览前 5 行，并统计有效行、重复词和问题行。\n'
              'CSV 模板带 UTF-8 BOM，Windows Excel 双击打开不会乱码。',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                key: const Key('download-csv-template'),
                onPressed: _busy ? null : _downloadTemplate,
                icon: const Icon(Icons.download_outlined),
                label: const Text('下载 CSV 模板'),
              ),
              FilledButton.icon(
                key: const Key('pick-import-file'),
                onPressed: _busy ? null : _pick,
                icon: const Icon(Icons.folder_open),
                label: const Text('选择 CSV / TSV / JSON'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (_preview != null) _PreviewCard(
            preview: _preview!,
            filename: _filename ?? '',
            nameController: _nameController,
            onConfirm: _busy ? null : _confirmImport,
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!),
          ],
        ],
      ),
    );
  }
}

class _BankTile extends StatelessWidget {
  const _BankTile({
    required this.overview,
    required this.active,
    required this.onSelect,
    this.onDelete,
  });

  final BankOverview overview;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final percent = (overview.masteryPercent * 100).round();
    return Material(
      color: active ? AppColors.tealSoft : AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: active ? AppColors.teal : AppColors.line),
          ),
          child: Row(
            children: [
              Icon(
                overview.bank.isBundled ? Icons.menu_book_outlined : Icons.folder_outlined,
                color: AppColors.tealDeep,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      overview.bank.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${overview.wordCount} 词  ·  掌握 $percent%',
                      style: const TextStyle(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
              if (active)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle, color: AppColors.teal),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: '删除词库',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.preview,
    required this.filename,
    required this.nameController,
    required this.onConfirm,
  });

  final ImportedBank preview;
  final String filename;
  final TextEditingController nameController;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('import-preview'),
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
            '导入预览  ·  $filename',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '格式 ${preview.format.toUpperCase()}'
            '${preview.hadBom ? '  ·  已去除 BOM' : ''}'
            '  ·  有效 ${preview.validCount}'
            '  ·  重复跳过 ${preview.duplicateCount}'
            '  ·  问题行 ${preview.malformedCount}',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: '新词库名称',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '前 ${preview.previewRows.length} 行',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final word in preview.previewRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${word.english}  ${word.phonetic ?? ''}  ${word.chinese}'
                '${word.unit == null ? '' : '  U${word.unit}'}'
                '${word.group == null ? '' : '/G${word.group}'}',
              ),
            ),
          if (preview.issues.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final issue in preview.issues.take(6))
              Text(
                issue.row == null ? issue.message : '第 ${issue.row} 行：${issue.message}',
                style: const TextStyle(color: AppColors.coral),
              ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('confirm-import'),
            onPressed: preview.words.isEmpty ? null : onConfirm,
            child: const Text('确认导入为新词库'),
          ),
        ],
      ),
    );
  }
}
