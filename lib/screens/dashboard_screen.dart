import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/checkin_strip.dart';
import '../widgets/launch_card.dart';
import '../widgets/mastery_card.dart';
import '../widgets/progress_ring.dart';
import 'familiar_filter_screen.dart';
import 'report_settings_screen.dart';
import 'review_screen.dart';
import 'wordbank_manager_screen.dart';
import 'shuffle_screen.dart';
import 'word_check_screen.dart';
import '../core/shuffle_drill.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.speech,
    this.onOpenTab,
  });

  final AppController controller;
  final SpeechService speech;
  final ValueChanged<int>? onOpenTab;

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats;
    final compact = AppBreakpoints.isCompact(context);
    final wide = !compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocab Sprint'),
        actions: [
          IconButton(
            key: const Key('open-report-settings'),
            tooltip: '学情报告与设置',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ReportSettingsScreen(
                    controller: controller,
                    speech: speech,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.assessment_outlined),
          ),
          IconButton(
            key: const Key('open-wordbank-manager'),
            tooltip: '词库管理与导入',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WordbankManagerScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(Icons.library_books_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, compact ? 4 : 8, 16, compact ? 16 : 40),
        children: [
          _HeroHeader(controller: controller),
          SizedBox(height: compact ? 10 : 16),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _ProgressPanel(stats: stats)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _MasteryGrid(stats: stats),
                      const SizedBox(height: 12),
                      _MetaRow(stats: stats),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            _ProgressPanel(stats: stats),
            const SizedBox(height: 8),
            _MasteryGrid(stats: stats),
            const SizedBox(height: 8),
            _MetaRow(stats: stats),
          ],
          SizedBox(height: compact ? 10 : 16),
          CheckinStrip(
            today: controller.clock(),
            checkinDays: controller.reviewCheckinDays,
            streak: stats.reviewStreak,
          ),
          const SizedBox(height: 20),
          Text(
            '学习路径',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          LaunchCard(
            icon: Icons.lightbulb_outline,
            title: '熟词筛选',
            subtitle: '点开释义，用小灯泡标记已经会的单词',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FamiliarFilterScreen(
                    controller: controller,
                    unitIndex: 0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          LaunchCard(
            icon: Icons.menu_book_outlined,
            title: '7 词教学',
            subtitle: '三击卡片 + 折返跑循环',
            onTap: () => onOpenTab?.call(1),
          ),
          const SizedBox(height: 10),
          LaunchCard(
            icon: Icons.shuffle,
            title: '乱序混推',
            subtitle: '从 7 词逐步扩展到 84 词',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ShuffleScreen(
                    controller: controller,
                    speech: speech,
                    scale: ShuffleScale.seven,
                    groupIndex: 0,
                    unitIndex: 0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          LaunchCard(
            icon: Icons.fact_check_outlined,
            title: '单词检查',
            subtitle: '勾选未掌握词，提交后进入复习队列',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WordCheckScreen(
                    controller: controller,
                    unitIndex: 0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          LaunchCard(
            icon: Icons.record_voice_over_outlined,
            title: '间隔复习',
            subtitle: stats.dueReviewCount == 0
                ? '当前没有到期单词'
                : '待复习 ${stats.dueReviewCount} 词 · 5 分钟到 15 天',
            onTap: () {
              if (stats.dueReviewCount == 0) {
                onOpenTab?.call(2);
                return;
              }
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
          ),
          const SizedBox(height: 20),
          Text(
            '学习模式',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<StudyMode>(
            segments: const [
              ButtonSegment(
                value: StudyMode.selfStudy,
                label: Text('自学'),
                icon: Icon(Icons.person_outline),
              ),
              ButtonSegment(
                value: StudyMode.tutor,
                label: Text('陪练'),
                icon: Icon(Icons.school_outlined),
              ),
            ],
            selected: {controller.studyMode},
            onSelectionChanged: (value) => controller.setStudyMode(value.first),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.controller});

  final AppController controller;

  void _openManager(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordbankManagerScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isCompact(context);
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: AppColors.tealDeep,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '今日课程',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.tealSoft,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          if (controller.banks.isEmpty)
            Text(
              '尚未导入词库',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            )
          else
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const Key('bank-switcher'),
                value: controller.activeBank?.id,
                dropdownColor: AppColors.card,
                iconEnabledColor: Colors.white,
                isExpanded: true,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                items: [
                  for (final bank in controller.banks)
                    DropdownMenuItem(
                      value: bank.id,
                      child: Text(
                        bank.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
                selectedItemBuilder: (context) => [
                  for (final bank in controller.banks)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        bank.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                ],
                onChanged: (id) {
                  if (id != null) controller.setActiveBank(id);
                },
              ),
            ),
          const SizedBox(height: 6),
          Text(
            '7 词一组 · 28 词一单元 · 本地间隔复习',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFD5EDE4),
                ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('hero-bank-manager'),
              onPressed: () => _openManager(context),
              icon: const Icon(Icons.swap_horiz, color: Colors.white),
              label: const Text(
                '切换词库 / 导入',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isCompact(context);
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          ProgressRing(
            learned: stats.learnedWords,
            total: stats.totalWords,
            size: compact ? 108 : 148,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '总进度',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '已学 ${stats.learnedWords} / ${stats.totalWords}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.slate,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '待复习 ${stats.dueReviewCount}  ·  错词 ${stats.mistakeCount}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.tealDeep,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MasteryGrid extends StatelessWidget {
  const _MasteryGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      key: const Key('mastery-grid'),
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppBreakpoints.isCompact(context) ? 8 : 10,
      crossAxisSpacing: AppBreakpoints.isCompact(context) ? 8 : 10,
      childAspectRatio: AppBreakpoints.isCompact(context) ? 1.85 : 1.55,
      children: [
        MasteryCard(
          label: '熟词',
          value: stats.familiarCount,
          color: AppColors.teal,
          background: AppColors.tealSoft,
          icon: Icons.lightbulb,
        ),
        MasteryCard(
          label: '已学',
          value: stats.learningCount,
          color: AppColors.learned,
          background: AppColors.learnedSoft,
          icon: Icons.auto_stories,
        ),
        MasteryCard(
          label: '待巩固',
          value: stats.unfamiliarCount,
          color: AppColors.amber,
          background: AppColors.amberSoft,
          icon: Icons.flag_outlined,
        ),
        MasteryCard(
          label: '未学',
          value: stats.unlearnedCount,
          color: AppColors.slate,
          background: const Color(0xFFE8EEEB),
          icon: Icons.hourglass_empty,
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '学习时长  ${formatStudyDuration(stats.studyDuration)}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
