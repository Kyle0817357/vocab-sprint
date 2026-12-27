import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/local_files.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class ReportSettingsScreen extends StatefulWidget {
  const ReportSettingsScreen({
    super.key,
    required this.controller,
    required this.speech,
  });

  final AppController controller;
  final SpeechService speech;

  @override
  State<ReportSettingsScreen> createState() => _ReportSettingsScreenState();
}

class _ReportSettingsScreenState extends State<ReportSettingsScreen> {
  final _files = const LocalFiles();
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
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _copySummary() async {
    final text = widget.controller.parentSummaryText();
    await Clipboard.setData(ClipboardData(text: text));
    setState(() => _message = '学情反馈已复制，可直接粘贴到家长群。');
  }

  Future<void> _exportBackup() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final json = await widget.controller.exportBackupJson();
      final path = await _files.saveText(
        filename: 'vocab_sprint_backup.json',
        content: json,
        allowedExtensions: const ['json'],
      );
      setState(() {
        _message = path == null ? '已取消备份。' : '备份已保存：$path';
      });
    } catch (error) {
      setState(() => _message = '备份失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final picked = await _files.pickText(allowedExtensions: const ['json']);
      if (picked == null) {
        setState(() => _busy = false);
        return;
      }
      await widget.controller.restoreBackupJson(picked.content);
      await widget.speech.applySettings(rate: widget.controller.speechSettings.rate);
      setState(() => _message = '备份已恢复。');
    } catch (error) {
      setState(() => _message = '恢复失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.controller.stats;
    final settings = widget.controller.speechSettings;
    final compact = AppBreakpoints.isCompact(context);
    return Scaffold(
      appBar: AppBar(title: const Text('学情报告与设置')),
      body: ListView(
        key: const Key('report-settings'),
        padding: EdgeInsets.fromLTRB(16, 8, 16, compact ? 16 : 32),
        children: [
          _SectionCard(
            title: '学习报告',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('词库：${widget.controller.activeBank?.name ?? '未选择'}'),
                const SizedBox(height: 6),
                Text('已学 ${stats.learnedWords} / ${stats.totalWords}'),
                Text(
                  '掌握 ${stats.masteredCount}  ·  熟词 ${stats.familiarCount}  ·  待巩固 ${stats.unfamiliarCount}  ·  未学 ${stats.unlearnedCount}',
                ),
                Text('连续打卡 ${stats.reviewStreak} 天  ·  学习时长 ${formatStudyDuration(stats.studyDuration)}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: '高频错词榜',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.controller.hardWords.isEmpty)
                  const Text('暂无错词。完成混推或复习后，这里会列出最需要强化的单词。')
                else
                  for (final entry in widget.controller.hardWords)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${entry.word.english}  ${entry.word.chinese}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '错 ${entry.missCount} 次',
                            style: const TextStyle(
                              color: AppColors.coral,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  key: const Key('reinforce-hard-words'),
                  onPressed: widget.controller.hardWords.isEmpty
                      ? null
                      : () async {
                          await widget.controller.reinforceHardWords();
                          setState(() => _message = '已将高频错词加入强化复习。');
                        },
                  child: const Text('全部加入强化复习'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: '学情反馈',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: const Key('parent-summary'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.controller.parentSummaryText(),
                    style: const TextStyle(height: 1.45),
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const Key('copy-parent-summary'),
                  onPressed: _copySummary,
                  icon: const Icon(Icons.copy),
                  label: const Text('一键生成并复制'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: '朗读设置',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('语速 ${settings.rate.toStringAsFixed(1)}x'),
                Slider(
                  key: const Key('speech-rate-slider'),
                  min: 0.6,
                  max: 1.2,
                  divisions: 6,
                  value: settings.rate.clamp(0.6, 1.2),
                  label: '${settings.rate.toStringAsFixed(1)}x',
                  onChanged: (value) async {
                    await widget.controller.updateSpeechSettings(
                      settings.copyWith(rate: value),
                    );
                    await widget.speech.applySettings(rate: value);
                  },
                ),
                Row(
                  children: [
                    const Expanded(child: Text('显示释义时自动朗读')),
                    Switch(
                      key: const Key('autoplay-toggle'),
                      value: settings.autoPlayOnReveal,
                      onChanged: (value) {
                        widget.controller.updateSpeechSettings(
                          settings.copyWith(autoPlayOnReveal: value),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: '本地备份',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('导出学习进度、打卡、复习计划和自定义词库，换电脑或手机也不会丢失。'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      key: const Key('export-backup'),
                      onPressed: _busy ? null : _exportBackup,
                      icon: const Icon(Icons.save_alt),
                      label: const Text('导出 JSON 备份'),
                    ),
                    OutlinedButton.icon(
                      key: const Key('restore-backup'),
                      onPressed: _busy ? null : _restoreBackup,
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('从备份恢复'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
